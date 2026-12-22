import 'dart:async';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';

import '../core/api_client.dart';
import '../core/health_sync.dart';
import '../core/phone_widget.dart';
import '../core/push_service.dart';
import '../core/session_store.dart';
import '../models/app_config.dart';
import '../models/attendance.dart';
import '../models/card_checkin.dart';
import '../models/catalog.dart';
import '../models/coaching.dart';
import '../models/member_actions.dart';
import '../models/gym_branding.dart';
import '../models/member_profile.dart';
import '../models/news.dart';
import '../models/occupancy.dart';
import '../models/gallery.dart';
import '../theme/forma_palette.dart';

enum SessionStatus { restoring, signedOut, signedIn }

/// App-wide session: who is signed in, for which gym, and that gym's palette.
///
/// The theme listens to [palette]: Forma before sign-in, the gym's colors after.
class SessionController extends ChangeNotifier with WidgetsBindingObserver {
  SessionController({ApiClient? api, SessionStore? store, this.retryDelays = _defaultRetryDelays})
      : api = api ?? ApiClient(),
        _store = store ?? SessionStore();

  static const _defaultRetryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 20),
    Duration(seconds: 40),
    Duration(seconds: 60),
  ];

  /// Waits between automatic profile retries while the server cannot be
  /// reached; the last one repeats until it answers.
  final List<Duration> retryDelays;

  final ApiClient api;
  final SessionStore _store;

  /// FCM push; [PushService.init] runs at launch, registration follows sign-in.
  late final PushService push = PushService(api)..onNewsChanged = refreshBadges;

  /// My health: watch data, once the member connects it.
  HealthSync get health => _health;
  late final _health = HealthSync(api);

  /// Best effort, and only for a member who connected it on this phone.
  void _syncHealth() {
    final id = profile?.member.id;
    if (id != null && appConfig.health && !appConfig.isGuest) unawaited(health.syncIfDue(id));
  }

  final _phoneWidget = PhoneWidget();

  /// Hands the phone's home-screen widget what it shows; [bookings] and [visits] when just loaded.
  void _updatePhoneWidget({List<MyBooking>? bookings, List<DateTime>? visits, CoachingToday? workout}) {
    if (status != SessionStatus.signedIn || api.token == null) return;
    // The gym's settings are not known yet: keep the last answer rather than "Not available at your gym".
    if (identical(appConfig, AppConfig.fallback)) return;
    unawaited(
      _phoneWidget.save(
        gym: gym?.name ?? '',
        config: appConfig,
        palette: palette,
        locale: locale,
        profile: profile,
        bookings: bookings,
        visits: visits,
        workout: workout,
      ),
    );
  }

  void showWorkoutOnPhone(CoachingToday today) => _updatePhoneWidget(workout: today);

  /// A home-screen widget that leads to one screen opened the app: go there, as a notification tap does.
  Future<void> _openFromPhoneWidget() async => push.open(await _phoneWidget.takeOpened());

  /// Unread News, shown on the Account tab and its News row.
  final newsUnread = ValueNotifier<int>(0);

  /// Orders waiting for the member's card payment or transfer screenshot (My activity → Orders).
  final ordersWaiting = ValueNotifier<int>(0);

  /// Counts class check-ins made by scanning, from any screen, so Home loads again.
  final classCheckIns = ValueNotifier<int>(0);

  SessionStatus status = SessionStatus.restoring;
  GymBranding? gym;
  MemberProfile? profile;
  bool mustChangePassword = false;

  /// The last profile refresh failed (offline, slow, or a server error), so
  /// [profile] is the copy saved on the phone, or null if there is none yet.
  bool profileRefreshFailed = false;

  /// That failure was the network (no answer or a timeout): the app retries
  /// on its own and again when it comes back to the foreground.
  bool offline = false;

  Timer? _retryTimer;
  int _retryAttempt = 0;
  bool _observingLifecycle = false;

  /// Modules and payment modes for this person at this gym (see [AppConfig]).
  AppConfig appConfig = AppConfig.fallback;

  /// Chosen language, or null to follow the phone. Survives sign-out.
  Locale? locale;

  /// Light, dark, or follow the phone (default). Survives sign-out.
  ThemeMode themeMode = ThemeMode.system;

  /// Shown once on the sign-in screen after the app signs the member out
  /// (session expired, or the gym turned the mobile app off).
  String? signOutNotice;
  String? lastUsername;

  FormaPalette get palette => gym?.resolvedPalette ?? FormaPalette.forma;

  /// On launch: reuse the saved token and the cached gym colors, then refresh.
  Future<void> restore() async {
    lastUsername = await _store.readLastUsername();
    final code = await _store.readLocale();
    locale = code == null ? null : Locale(code);
    themeMode = switch (await _store.readThemeMode()) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final token = await _store.readToken();
    if (token == null) {
      unawaited(_phoneWidget.clear());
      status = SessionStatus.signedOut;
      notifyListeners();
      return;
    }
    api.token = token;
    gym = await _store.readGym();
    appConfig = await _store.readAppConfig() ?? AppConfig.fallback;
    // The saved profile lets Home and the check-in QR open without a network.
    final savedProfile = await _store.readProfileJson();
    if (savedProfile != null) {
      try {
        profile = MemberProfile.fromJson(savedProfile);
      } catch (_) {}
    }
    status = SessionStatus.signedIn;
    _observeLifecycle();
    notifyListeners();
    _updatePhoneWidget();
    unawaited(_openFromPhoneWidget());
    _registerPush();
    push.sendPendingRead();
    unawaited(refreshBadges());
    // Offline is fine: the saved copy stays, Home says so, and the app retries.
    await _refreshQuietly();
  }

  /// Switch the app language: "en", "ar", or null for the phone's language.
  Future<void> setLocale(String? code) async {
    locale = code == null ? null : Locale(code);
    await _store.writeLocale(code);
    notifyListeners();
    _updatePhoneWidget();
    unawaited(push.updateLocale());
  }

  /// Switch light / dark, or [ThemeMode.system] to follow the phone.
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _store.writeThemeMode(switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => null,
    });
    notifyListeners();
  }

  /// The general Forma sign-in. Members: `<gym-slug>.<member-id>`; guests: `<gym-slug>.g<system-id>`.
  Future<void> login(String username, String password) async {
    final clean = username.trim().toLowerCase();
    final data = await api.post('/member-portal/login', {'username': clean, 'password': password});
    final token = data['token'] as String?;
    if (token == null) {
      // An older backend that does not know the mobile client header.
      throw ApiException(500, 'This server does not support the mobile app yet.');
    }
    api.token = token;
    await _store.writeToken(token);
    await _store.writeLastUsername(clean);
    lastUsername = clean;

    final gymJson = data['gym'];
    if (gymJson is Map<String, dynamic>) {
      gym = GymBranding.fromJson(gymJson);
      await _store.writeGym(gym!);
    }
    await _adoptConfig(data['appConfig']);
    mustChangePassword = data['mustChangePassword'] == true;
    signOutNotice = null;
    status = SessionStatus.signedIn;
    _observeLifecycle();
    notifyListeners();
    unawaited(_openFromPhoneWidget());
    _registerPush();
    push.sendPendingRead();
    unawaited(refreshBadges());

    await _refreshQuietly();
  }

  /// Push is best effort and never blocks sign-in.
  void _registerPush() => unawaited(push.register(localeOf: () => locale?.languageCode));

  /// Refresh without surfacing errors; screens show their own retry state.
  Future<void> _refreshQuietly() async {
    try {
      await refreshProfile();
    } catch (_) {}
  }

  Future<MemberProfile> refreshProfile() async {
    try {
      final data = await api.get('/member-portal/me');
      profile = MemberProfile.fromJson(data);
      _markProfileFresh();
      unawaited(_store.writeProfileJson(data));
      final gymJson = data['gym'];
      if (gymJson is Map<String, dynamic>) {
        // The gym may have changed its colors or logo since the last launch.
        gym = GymBranding.fromJson(gymJson);
        await _store.writeGym(gym!);
      }
      await _adoptConfig(data['appConfig']);
      mustChangePassword = data['mustChangePassword'] == true;
      notifyListeners();
      _updatePhoneWidget();
      _syncHealth();
      return profile!;
    } on ApiException catch (e) {
      await handleApiError(e);
      if (status == SessionStatus.signedIn) _markProfileFailed(network: e.statusCode == 0);
      rethrow;
    }
  }

  void _markProfileFresh() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryAttempt = 0;
    profileRefreshFailed = false;
    offline = false;
  }

  void _markProfileFailed({required bool network}) {
    profileRefreshFailed = true;
    offline = network;
    notifyListeners();
    if (network) _scheduleRetry();
  }

  /// Backs off while the server cannot be reached; a success stops it.
  void _scheduleRetry() {
    if (_retryTimer?.isActive == true || retryDelays.isEmpty) return;
    final delay = retryDelays[_retryAttempt.clamp(0, retryDelays.length - 1)];
    _retryAttempt++;
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      if (status == SessionStatus.signedIn) unawaited(_refreshQuietly());
    });
  }

  void _observeLifecycle() {
    if (_observingLifecycle) return;
    _observingLifecycle = true;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Back in the foreground after a failed refresh: try again straight away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || status != SessionStatus.signedIn) return;
    unawaited(refreshBadges());
    unawaited(_openFromPhoneWidget());
    _syncHealth();
    if (!profileRefreshFailed) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    unawaited(_refreshQuietly());
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    if (_observingLifecycle) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Re-reads only the app config, e.g. after the gym switched a module off.
  Future<void> refreshConfig() async {
    try {
      final data = await api.get('/member-portal/config');
      await _adoptConfig(data['appConfig']);
      notifyListeners();
      _updatePhoneWidget();
    } on ApiException catch (e) {
      await handleApiError(e);
      rethrow;
    }
  }

  /// Re-reads the News and Orders counts. Quiet: a server without News (404) or no network keeps the last counts.
  Future<void> refreshBadges() async {
    if (status != SessionStatus.signedIn) return;
    final token = api.token;
    try {
      final data = await api.get('/member-portal/badges');
      if (api.token != token) return; // Signed out or in again meanwhile.
      newsUnread.value = (data['news'] as num?)?.toInt() ?? 0;
      ordersWaiting.value = (data['orders'] as num?)?.toInt() ?? 0;
    } catch (_) {}
  }

  void _adoptUnread(Map<String, dynamic> data) {
    final unread = data['unread'];
    if (unread is num) newsUnread.value = unread.toInt();
  }

  /// Newest first; [before] is the last page's `nextCursor`.
  Future<NewsPage> news({String? before, bool unreadOnly = false}) => _guarded(() async {
    final page = NewsPage.fromJson(
      await api.get('/member-portal/news', query: {'before': ?before, if (unreadOnly) 'unread': 'true'}),
    );
    newsUnread.value = page.unread;
    return page;
  });

  Future<void> readNews(String id) => _guarded(() async => _adoptUnread(await api.post('/member-portal/news/$id/read')));

  /// [upTo]: the newest item on screen, so one that arrived meanwhile stays unread.
  Future<void> readAllNews(String upTo) =>
      _guarded(() async => _adoptUnread(await api.post('/member-portal/news/read-all', {'upTo': upTo})));

  Future<void> _adoptConfig(dynamic json) async {
    if (json is! Map<String, dynamic>) return;
    appConfig = AppConfig.fromJson(json);
    await _store.writeAppConfig(appConfig);
  }

  Future<AttendancePage> attendance({int page = 1, int limit = 20}) async {
    final token = api.token;
    try {
      final data = await api.get('/member-portal/attendance', query: {'page': page, 'limit': limit});
      final result = AttendancePage.fromJson(data);
      if (page == 1 && api.token == token) {
        _updatePhoneWidget(visits: result.items.map((c) => c.at).whereType<DateTime>().toList());
      }
      return result;
    } on ApiException catch (e) {
      await handleApiError(e);
      rethrow;
    }
  }

  /// Runs a member call; on a session or module error, reacts first (sign out or
  /// refresh the tabs) and then rethrows so the screen can show the message.
  Future<T> _guarded<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      await handleApiError(e);
      rethrow;
    }
  }

  Future<List<CatalogPackage>> catalogPackages() => _guarded(() async {
        final data = await api.get('/member-portal/catalog/packages');
        return (data['packages'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CatalogPackage.fromJson)
            .toList();
      });

  /// One page of Shop packages, cheapest first; page 1 also lists the categories.
  /// [category] is a category id or [CatalogCategory.none]; [search] matches names.
  Future<CatalogPackagePage> catalogPackagePage({String? category, String? search, int page = 1, int limit = 10}) =>
      _guarded(() async {
        final data = await api.get('/member-portal/catalog/packages', query: {
          'page': page,
          'limit': limit,
          if (category != null && category.isNotEmpty) 'category': category,
          if (search != null && search.trim().isNotEmpty) 'q': search.trim(),
        });
        return CatalogPackagePage.fromJson(data);
      });

  Future<Schedule> catalogSchedule({String? branchId}) => _guarded(() async {
        final data = await api.get('/member-portal/catalog/schedule',
            query: branchId == null || branchId.isEmpty ? null : {'locationId': branchId});
        return Schedule.fromJson(data);
      });

  Future<CatalogDropIns> catalogDropIns() => _guarded(() async {
        return CatalogDropIns.fromJson(await api.get('/member-portal/catalog/drop-ins'));
      });

  // ── Bookings, orders and requests (Phase 3) ────────────────────────────────

  /// Card taps waiting for the member to say what they are checking in for.
  Future<List<CardCheckInChoice>> pendingCardChoices() => _guarded(() async =>
      CardCheckInChoice.listFromJson(await api.get('/member-portal/card-checkin/pending')));

  /// Answer a card tap; throws [ApiException] when the check-in was refused or timed out.
  Future<Map<String, dynamic>> resolveCardChoice(String entryId, String key) =>
      _guarded(() => api.post('/member-portal/card-checkin/$entryId/resolve', {'key': key}));

  /// Check into a class with a scanned class QR (the code or the whole URL).
  /// Throws [ApiException] when refused (expired code, no package for this class, full…).
  Future<Map<String, dynamic>> classCheckIn(String code) => _guarded(() async {
    final data = await api.post('/member-portal/class-check-in', {'token': code});
    classCheckIns.value++;
    return data;
  });

  /// How busy the gym's branches are now, plus today's peak hours.
  Future<GymOccupancy> occupancy() =>
      _guarded(() async => GymOccupancy.fromJson(await api.get('/member-portal/occupancy')));

  /// The gym's branch photos; empty when the gym has the Gallery off.
  Future<GymGallery> gallery() => _guarded(() async => GymGallery.fromJson(await api.get('/member-portal/gallery')));

  Future<MyBookings> myBookings() => _guarded(() async {
    final token = api.token;
    final result = MyBookings.fromJson(await api.get('/member-portal/bookings'));
    if (api.token == token) _updatePhoneWidget(bookings: result.upcoming);
    return result;
  });

  /// Book a class. The server decides: included in the package, or a drop-in,
  /// paid at the gym or by card ([paymentMode] "at_gym" / "online").
  Future<MyBooking> bookSlot(String slotId, {String? paymentMode}) => _guarded(() async {
        final data = await api.post('/member-portal/bookings', {
          'slotId': slotId,
          'paymentMode': ?paymentMode,
        });
        final booking = MyBooking.fromJson(data['booking'] as Map<String, dynamic>);
        _phoneWidget.booked(booking);
        _updatePhoneWidget();
        return booking;
      });

  Future<void> cancelBooking(String bookingId) => _guarded(() async {
    await api.post('/member-portal/bookings/$bookingId/cancel');
    _phoneWidget.cancelled(bookingId);
    _updatePhoneWidget();
  });

  /// Join the waitlist of a full class.
  Future<void> joinWaitlist(String slotId) => _guarded(() => api.post('/member-portal/waitlist/$slotId'));

  /// Leave a class's waitlist (a seat held for the member goes to the next in line).
  Future<void> leaveWaitlist(String slotId) => _guarded(() => api.delete('/member-portal/waitlist/$slotId'));

  Future<List<MyOrder>> myOrders() => _guarded(() async {
        final data = await api.get('/member-portal/orders');
        unawaited(refreshBadges()); // The Orders count follows the list.
        return (data['orders'] as List? ?? const []).whereType<Map<String, dynamic>>().map(MyOrder.fromJson).toList();
      });

  /// Order a package, paid at reception ("at_gym") or by InstaPay ("instapay").
  /// [idempotencyKey] makes a retry safe.
  Future<MyOrder> orderPackage(String packageId, {required String idempotencyKey, String paymentMode = 'at_gym'}) =>
      _guarded(() async {
        final data = await api.post('/member-portal/orders', {
          'kind': 'package',
          'packageId': packageId,
          'paymentMode': paymentMode,
          'idempotencyKey': idempotencyKey,
        });
        unawaited(refreshBadges());
        return MyOrder.fromJson(data['order'] as Map<String, dynamic>);
      });

  Future<MyOrder> order(String orderId) => _guarded(() async {
        final data = await api.get('/member-portal/orders/$orderId');
        return MyOrder.fromJson(data['order'] as Map<String, dynamic>);
      });

  /// Sends the InstaPay transfer screenshot; the order then waits for the gym's check.
  Future<MyOrder> uploadPaymentProof(String orderId, {required List<int> bytes, required String filename}) =>
      _guarded(() async {
        final data = await api.postFile('/member-portal/orders/$orderId/proof', field: 'proof', bytes: bytes, filename: filename);
        unawaited(refreshBadges());
        return MyOrder.fromJson(data['order'] as Map<String, dynamic>);
      });

  /// Sets the member's own app picture (jpg, png or webp bytes), then reloads the profile.
  Future<void> uploadPhoto({required List<int> bytes, required String filename}) => _guarded(() async {
        await api.postFile('/member-portal/me/photo', field: 'image', bytes: bytes, filename: filename);
        await refreshProfile();
      });

  /// Removes the member's own app picture; the gym's check-in photo stays.
  Future<void> removePhoto() => _guarded(() async {
        await api.delete('/member-portal/me/photo');
        await refreshProfile();
      });

  /// Opens the gym's card payment page for an unpaid card order.
  Future<CardCheckout> startCardCheckout(String orderId) => _guarded(() async {
        final data = await api.post('/member-portal/orders/$orderId/checkout');
        return CardCheckout(
          checkoutUrl: '${data['checkoutUrl']}',
          returnUrl: '${data['returnUrl']}',
          order: MyOrder.fromJson(data['order'] as Map<String, dynamic>),
        );
      });

  Future<void> cancelOrder(String orderId) => _guarded(() async {
    await api.post('/member-portal/orders/$orderId/cancel');
    unawaited(refreshBadges());
  });

  Future<MyRequests> myRequests() => _guarded(() async => MyRequests.fromJson(await api.get('/member-portal/requests')));

  /// [startDate] is the gym-local day as YYYY-MM-DD.
  Future<void> requestFreeze({required String startDate, required int days, String? note}) => _guarded(() =>
      api.post('/member-portal/requests', {'type': 'freeze', 'startDate': startDate, 'days': days, 'note': note ?? ''}));

  Future<void> requestPtSession({required String preferredTime, String? note}) => _guarded(() =>
      api.post('/member-portal/requests', {'type': 'pt_session', 'preferredTime': preferredTime, 'note': note ?? ''}));

  Future<void> cancelRequest(String requestId) =>
      _guarded(() => api.post('/member-portal/requests/$requestId/cancel'));

  Future<void> changePassword(String current, String next) async {
    try {
      final data = await api.post('/member-portal/password', {'currentPassword': current, 'newPassword': next});
      // The backend bumps the token version; keep this device signed in with the new token.
      final token = data['token'] as String?;
      if (token != null) {
        api.token = token;
        await _store.writeToken(token);
      }
      mustChangePassword = false;
      notifyListeners();
    } on ApiException catch (e) {
      await handleApiError(e);
      rethrow;
    }
  }

  /// Deletes this member's app account after checking [password], then signs out.
  /// The server removes the login and push registrations; the gym keeps its member records.
  Future<void> deleteAccount(String password, {String? notice}) async {
    try {
      await api.post('/member-portal/account/delete', {'password': password});
    } on ApiException catch (e) {
      await handleApiError(e);
      rethrow;
    }
    // A new login later must not start sending watch data again on its own.
    final id = profile?.member.id;
    if (id != null) await health.forget(id);
    await logout(notice: notice);
  }

  bool _signingOut = false;

  Future<void> logout({String? notice}) async {
    // Several requests can fail together; sign out once.
    if (_signingOut) return;
    _signingOut = true;
    try {
      await _logout(notice);
    } finally {
      _signingOut = false;
    }
  }

  /// The longest a sign-out waits on the server before finishing on the phone.
  static const signOutServerWait = Duration(seconds: 4);

  Future<void> _logout(String? notice) async {
    // Tell the server while the token still works (so it stops pushing to this
    // phone), both calls side by side and capped: on a weak connection each
    // could otherwise wait out the full request timeout. Signing out locally is
    // what matters; a call still in flight finishes or fails on its own.
    final hadToken = api.token != null;
    await Future.wait<void>([
      push.unregister(),
      if (hadToken) api.post('/member-portal/logout').then((_) {}, onError: (_) {}),
    ]).timeout(signOutServerWait, onTimeout: () => const []);
    api.token = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryAttempt = 0;
    profileRefreshFailed = false;
    offline = false;
    unawaited(_phoneWidget.clear());
    await _store.clear();
    gym = null;
    profile = null;
    appConfig = AppConfig.fallback;
    newsUnread.value = 0;
    ordersWaiting.value = 0;
    mustChangePassword = false;
    signOutNotice = notice;
    status = SessionStatus.signedOut;
    notifyListeners();
  }

  /// Reacts to a failed member call: refresh the tabs for a switched-off module, sign out for an ended session.
  Future<void> handleApiError(ApiException e) async {
    // A late answer for a session already signed out (or replaced by a new sign-in) changes nothing.
    if (e.sentToken != null && e.sentToken != api.token) return;
    // A module the gym just switched off: refresh the tabs, stay signed in.
    if (e.isModuleDisabled || e.isMembersOnly) {
      try {
        await refreshConfig();
      } catch (_) {}
      return;
    }
    // 401: session expired or revoked. 403 on member routes: the gym turned the
    // app off (MOBILE_APP_NOT_ENABLED), turned guests off (GUEST_ACCESS_DISABLED)
    // or the gym is locked (tenantLoginDeniedPayload).
    if (e.isAuthError || e.endsSession) {
      await logout(notice: e.message);
    }
  }
}
