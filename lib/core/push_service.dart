import 'dart:async';
import 'dart:convert';

import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'api_client.dart';

/// Push notifications through Firebase Cloud Messaging (project forma-app-member).
///
/// The server sends notification messages with a `data.section` naming where a
/// tap should land: an inner My activity tab ("orders", "bookings", "requests",
/// "packages") or a shell tab. [opened] carries that section to the home shell.
///
/// Push is best effort. If Firebase can't start (an iOS build before
/// GoogleService-Info.plist is added, desktop, web), the app runs without it.
class PushService {
  PushService(this._api);

  final ApiClient _api;

  /// Section of the CHECKIN_CHOICE push sent after a card tap with more than one option.
  static const cardChoiceSection = 'checkin';

  /// The section the member opened from a notification; the home shell resets it to null.
  final ValueNotifier<String?> opened = ValueNotifier<String?>(null);

  /// A push arrived or one was marked read: the session re-reads the News count.
  VoidCallback? onNewsChanged;

  static const _channel = AndroidNotificationChannel(
    'forma_updates', // also named in AndroidManifest.xml
    'Gym updates',
    description: 'Orders, bookings and requests at your gym',
    importance: Importance.high,
  );

  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  /// The Firebase Installation ID (FID) the server has for this phone.
  String? _registeredFid;
  StreamSubscription<String>? _registeredSub;
  String? Function()? _localeOf;

  static bool get _supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void>? _initFuture;

  /// Starts Firebase and the tap listeners. Runs once; call at launch without
  /// awaiting, so push can never hold up the app. [register] waits for it.
  Future<void> init() => _initFuture ??= _init().timeout(const Duration(seconds: 20)).catchError((Object e) {
        debugPrint('Push off: start-up failed ($e)');
      });

  Future<void> _init() async {
    if (!_supported) return;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Push off: Firebase did not start ($e)');
      return;
    }
    debugPrint('Push: Firebase started');

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_forma'),
        // FirebaseMessaging asks for permission; don't ask twice.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => _openPayload(r.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    final messaging = FirebaseMessaging.instance;
    // iOS shows banners itself while the app is open; Android goes through [_showForeground].
    await messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    FirebaseMessaging.onMessage.listen((m) {
      // A card tap asking "what are you checking in for?" opens the choice right away.
      if (m.data['section']?.toString() == cardChoiceSection) {
        open(cardChoiceSection);
        return;
      }
      onNewsChanged?.call();
      _showForeground(m);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((m) => openData(m.data));

    _ready = true;
    debugPrint('Push: ready');

    // The app was launched by tapping a notification while it was closed.
    final initial = await messaging.getInitialMessage();
    if (initial != null) openData(initial.data);
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) _openPayload(launch!.notificationResponse?.payload);
  }

  /// After sign-in (or on launch when already signed in): ask permission once and
  /// tell the server this phone's Firebase Installation ID, which the server sends
  /// to. [localeOf] gives the language the server should write in ("en" / "ar").
  Future<void> register({required String? Function() localeOf}) async {
    _localeOf = localeOf;
    await init();
    if (!_ready) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      // A new FID (app data cleared, ID rotated) arrives here.
      _registeredSub ??= messaging.onRegistered.listen((fid) => _send(fid).catchError((_) {}));
      await messaging.register();
      // Also send the current one: onRegistered may not fire for a phone already registered.
      await _send(await FirebaseInstallations.instance.getId());
      debugPrint('Push: phone registered with the server');
    } catch (e) {
      debugPrint('Push register failed: $e');
    }
  }

  /// The member changed the app language: send it so pushes follow.
  Future<void> updateLocale() async {
    final fid = _registeredFid;
    if (!_ready || fid == null) return;
    try {
      await _send(fid);
    } catch (_) {}
  }

  /// Before sign-out, while the session token still works: stop pushes to this phone.
  Future<void> unregister() async {
    await _registeredSub?.cancel();
    _registeredSub = null;
    final fid = _registeredFid;
    _registeredFid = null;
    if (!_ready || fid == null) return;
    try {
      await _api.post('/member-portal/devices/remove', {'fid': fid});
    } catch (_) {
      // The server also drops tokens FCM reports as dead.
    }
  }

  Future<void> _send(String fid) async {
    await _api.post('/member-portal/devices', {
      'fid': fid,
      'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      'locale': _localeOf?.call() ?? PlatformDispatcher.instance.locale.languageCode,
    });
    _registeredFid = fid;
  }

  static const _restId = 7101;

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  /// Android, while a rest runs: a silent notification that counts down by itself and goes at zero.
  /// Not kept in News. Needs push to have started (it shares the notification plugin).
  Future<void> showRest({
    required DateTime end,
    required String channelName,
    required String title,
    required String body,
  }) async {
    if (!_ready || _ios) return;
    try {
      final left = end.difference(DateTime.now());
      if (left <= Duration.zero) return;
      await _local.show(
        id: _restId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'forma_rest',
            channelName,
            importance: Importance.low,
            priority: Priority.low,
            playSound: false,
            enableVibration: false,
            onlyAlertOnce: true,
            silent: true,
            showWhen: true,
            when: end.millisecondsSinceEpoch,
            usesChronometer: true,
            chronometerCountDown: true,
            timeoutAfter: left.inMilliseconds,
            icon: '@drawable/ic_stat_forma',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Rest notification failed: $e');
    }
  }

  /// iPhone, when Today leaves the screen during a rest: "Rest is over" at [end], with sound.
  Future<void> scheduleRestOver({required DateTime end, required String title, required String body}) async {
    if (!_ready || !_ios || !end.isAfter(DateTime.now())) return;
    try {
      await _local.zonedSchedule(
        id: _restId,
        scheduledDate: tz.TZDateTime.from(end, tz.UTC),
        title: title,
        body: body,
        androidScheduleMode: AndroidScheduleMode.inexact,
        notificationDetails: const NotificationDetails(iOS: DarwinNotificationDetails()),
      );
    } catch (e) {
      debugPrint('Rest notification failed: $e');
    }
  }

  /// Back on screen: the rest bar takes over from the scheduled iPhone notification.
  Future<void> cancelRestOver() async {
    if (_ios) await cancelRest();
  }

  /// The rest was skipped, ended on screen, or the workout is done.
  Future<void> cancelRest() async {
    if (!_ready) return;
    try {
      await _local.cancel(id: _restId);
    } catch (_) {}
  }

  /// Android does not show notification messages while the app is open; show them here.
  void _showForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null || defaultTargetPlatform != TargetPlatform.android) return;
    _local.show(
      id: message.messageId?.hashCode ?? n.hashCode,
      title: n.title,
      body: n.body,
      payload: jsonEncode({'section': message.data['section'], 'newsId': message.data['newsId']}),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_stat_forma',
        ),
      ),
    );
  }

  /// A local notification's payload: `{section, newsId}` as JSON, or a bare section from older builds.
  void _openPayload(String? payload) {
    if (payload == null || !payload.startsWith('{')) return open(payload);
    try {
      openData(jsonDecode(payload) as Map<String, dynamic>);
    } catch (_) {}
  }

  /// A tapped push (also its local copy): mark its News item read, then open its section.
  void openData(Map<String, dynamic> data) {
    final newsId = data['newsId']?.toString();
    if (newsId != null && newsId.isNotEmpty) {
      _pendingRead = newsId;
      // On a cold launch the session token may not be read yet; the session calls this again once it is.
      sendPendingRead();
    }
    open(data['section']?.toString());
  }

  String? _pendingRead;

  /// Marks the last tapped push read, once there is a session to send it with.
  void sendPendingRead() {
    final id = _pendingRead;
    if (id == null || _api.token == null) return;
    _pendingRead = null;
    unawaited(_api.post('/member-portal/news/$id/read').then((_) => onNewsChanged?.call(), onError: (_) {}));
  }

  /// Sends the member to [section], as a notification tap does (News rows use it too).
  void open(String? section) {
    if (section == null || section.isEmpty) return;
    // Re-set even when unchanged, so tapping two order pushes in a row both land.
    opened.value = null;
    opened.value = section;
  }
}
