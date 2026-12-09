import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';

import '../core/api_client.dart';
import '../core/session_store.dart';
import '../models/app_config.dart';
import '../models/attendance.dart';
import '../models/catalog.dart';
import '../models/member_actions.dart';
import '../models/gym_branding.dart';
import '../models/member_profile.dart';
import '../theme/forma_palette.dart';

enum SessionStatus { restoring, signedOut, signedIn }

/// App-wide session: who is signed in, for which gym, and that gym's palette.
///
/// The theme listens to [palette]: Forma before sign-in, the gym's colors after.
class SessionController extends ChangeNotifier {
  SessionController({ApiClient? api, SessionStore? store})
      : api = api ?? ApiClient(),
        _store = store ?? SessionStore();

  final ApiClient api;
  final SessionStore _store;

  SessionStatus status = SessionStatus.restoring;
  GymBranding? gym;
  MemberProfile? profile;
  bool mustChangePassword = false;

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
      status = SessionStatus.signedOut;
      notifyListeners();
      return;
    }
    api.token = token;
    gym = await _store.readGym();
    appConfig = await _store.readAppConfig() ?? AppConfig.fallback;
    status = SessionStatus.signedIn;
    notifyListeners();
    // Offline is fine: the cached colors stay and the home screen shows the error.
    await _refreshQuietly();
  }

  /// Switch the app language: "en", "ar", or null for the phone's language.
  Future<void> setLocale(String? code) async {
    locale = code == null ? null : Locale(code);
    await _store.writeLocale(code);
    notifyListeners();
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
    notifyListeners();

    await _refreshQuietly();
  }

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
      final gymJson = data['gym'];
      if (gymJson is Map<String, dynamic>) {
        // The gym may have changed its colors or logo since the last launch.
        gym = GymBranding.fromJson(gymJson);
        await _store.writeGym(gym!);
      }
      await _adoptConfig(data['appConfig']);
      mustChangePassword = data['mustChangePassword'] == true;
      notifyListeners();
      return profile!;
    } on ApiException catch (e) {
      await _handleSessionError(e);
      rethrow;
    }
  }

  /// Re-reads only the app config, e.g. after the gym switched a module off.
  Future<void> refreshConfig() async {
    try {
      final data = await api.get('/member-portal/config');
      await _adoptConfig(data['appConfig']);
      notifyListeners();
    } on ApiException catch (e) {
      await _handleSessionError(e);
      rethrow;
    }
  }

  Future<void> _adoptConfig(dynamic json) async {
    if (json is! Map<String, dynamic>) return;
    appConfig = AppConfig.fromJson(json);
    await _store.writeAppConfig(appConfig);
  }

  Future<AttendancePage> attendance({int page = 1, int limit = 20}) async {
    try {
      final data = await api.get('/member-portal/attendance', query: {'page': page, 'limit': limit});
      return AttendancePage.fromJson(data);
    } on ApiException catch (e) {
      await _handleSessionError(e);
      rethrow;
    }
  }

  /// Runs a member call; on a session or module error, reacts first (sign out or
  /// refresh the tabs) and then rethrows so the screen can show the message.
  Future<T> _guarded<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      await _handleSessionError(e);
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

  Future<MyBookings> myBookings() => _guarded(() async => MyBookings.fromJson(await api.get('/member-portal/bookings')));

  /// Book a class. The server decides: included in the package, or a drop-in,
  /// paid at the gym or by card ([paymentMode] "at_gym" / "online").
  Future<MyBooking> bookSlot(String slotId, {String? paymentMode}) => _guarded(() async {
        final data = await api.post('/member-portal/bookings', {
          'slotId': slotId,
          'paymentMode': ?paymentMode,
        });
        return MyBooking.fromJson(data['booking'] as Map<String, dynamic>);
      });

  Future<void> cancelBooking(String bookingId) =>
      _guarded(() => api.post('/member-portal/bookings/$bookingId/cancel'));

  Future<List<MyOrder>> myOrders() => _guarded(() async {
        final data = await api.get('/member-portal/orders');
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
        return MyOrder.fromJson(data['order'] as Map<String, dynamic>);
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

  Future<void> cancelOrder(String orderId) => _guarded(() => api.post('/member-portal/orders/$orderId/cancel'));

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
      await _handleSessionError(e);
      rethrow;
    }
  }

  Future<void> logout({String? notice}) async {
    try {
      if (api.token != null) await api.post('/member-portal/logout');
    } catch (_) {
      // Signing out locally is what matters.
    }
    api.token = null;
    await _store.clear();
    gym = null;
    profile = null;
    appConfig = AppConfig.fallback;
    mustChangePassword = false;
    signOutNotice = notice;
    status = SessionStatus.signedOut;
    notifyListeners();
  }

  Future<void> _handleSessionError(ApiException e) async {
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
