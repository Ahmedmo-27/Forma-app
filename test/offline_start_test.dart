import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _me = {
  'member': {'id': 'm1', 'name': 'Sara Adel', 'memberId': 1042, 'checkInCode': '1042'},
  'currentSubscription': null,
  'subscriptions': [],
};

/// A server that is unreachable until [online] is set.
class _Net {
  bool online = false;
  int meCalls = 0;

  MockClient get client => MockClient((req) async {
        if (req.url.path.endsWith('/member-portal/me')) meCalls++;
        if (!online) throw http.ClientException('offline');
        if (req.url.path.endsWith('/member-portal/me')) return http.Response(jsonEncode(_me), 200);
        return http.Response('{}', 200);
      });
}

Widget _app(SessionController session) => SessionScope(
      controller: session,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: TenantTheme.build(FormaPalette.forma),
        home: const Scaffold(body: HomeTab()),
      ),
    );

SessionController _session(_Net net) => SessionController(
      api: ApiClient(httpClient: net.client, baseUrl: 'https://x.test/api'),
      retryDelays: const [Duration(seconds: 5)],
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  signOutOnWeakNetwork();

  testWidgets('offline on the first launch: Home says it could not load instead of loading forever', (t) async {
    FlutterSecureStorage.setMockInitialValues({'forma_member_token': 'tok'});
    final net = _Net();
    final session = _session(net);
    await t.runAsync(session.restore);
    await t.pumpWidget(_app(session));
    await t.pump();

    expect(session.profileRefreshFailed, isTrue);
    expect(session.offline, isTrue);
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('Could not load your membership.'), findsOneWidget);
    session.dispose();
  });

  testWidgets('offline with a saved profile: the QR shows, with an offline note', (t) async {
    FlutterSecureStorage.setMockInitialValues({'forma_member_token': 'tok', 'forma_member_profile': jsonEncode(_me)});
    final net = _Net();
    final session = _session(net);
    await t.runAsync(session.restore);
    await t.pumpWidget(_app(session));
    await t.pump();

    expect(session.profile?.member.checkInCode, '1042');
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.textContaining("You're offline"), findsOneWidget);
    session.dispose();
  });

  testWidgets('the app retries on its own and clears the note once the server answers', (t) async {
    FlutterSecureStorage.setMockInitialValues({'forma_member_token': 'tok'});
    final net = _Net();
    final session = _session(net);
    await t.runAsync(session.restore);
    await t.pumpWidget(_app(session));
    await t.pump();
    final callsWhileOffline = net.meCalls;

    net.online = true;
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 6)));
    await t.pump();

    expect(net.meCalls, greaterThan(callsWhileOffline));
    expect(session.profileRefreshFailed, isFalse);
    expect(find.text('Could not load your membership.'), findsNothing);
    expect(find.byType(QrImageView), findsOneWidget);

    // The fresh answer is saved for the next offline launch.
    final saved = await t.runAsync(() => const FlutterSecureStorage().read(key: 'forma_member_profile'));
    expect(saved, isNotNull);
    session.dispose();
  });

  testWidgets('signing out removes the saved profile', (t) async {
    FlutterSecureStorage.setMockInitialValues({'forma_member_token': 'tok', 'forma_member_profile': jsonEncode(_me)});
    final net = _Net()..online = true;
    final session = _session(net);
    await t.runAsync(session.restore);
    await t.runAsync(session.logout);
    final saved = await t.runAsync(() => const FlutterSecureStorage().read(key: 'forma_member_profile'));
    expect(saved, isNull);
    expect(session.profile, isNull);
    session.dispose();
  });
}

void signOutOnWeakNetwork() {
  testWidgets('signing out on a connection that never answers finishes in seconds', (t) async {
    FlutterSecureStorage.setMockInitialValues({'forma_member_token': 'tok'});
    final hanging = MockClient((_) => Completer<http.Response>().future);
    final session = SessionController(
      api: ApiClient(httpClient: hanging, baseUrl: 'https://x.test/api')..token = 'tok',
      retryDelays: const [],
    )..status = SessionStatus.signedIn;
    var done = false;
    unawaited(session.logout().then((_) => done = true));
    await t.pump(SessionController.signOutServerWait + const Duration(milliseconds: 100));
    await t.pump();
    expect(done, isTrue);
    expect(session.status, SessionStatus.signedOut);
    // Let the abandoned request time out so no timer outlives the test.
    await t.pump(const Duration(seconds: 20));
    session.dispose();
  });
}
