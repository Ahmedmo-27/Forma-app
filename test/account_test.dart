import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/core/api_client.dart';
import 'package:forma_member/l10n/l10n.dart';
import 'package:forma_member/models/member_profile.dart';
import 'package:forma_member/screens/account_tab.dart';
import 'package:forma_member/screens/change_password_screen.dart';
import 'package:forma_member/screens/delete_account_screen.dart';
import 'package:forma_member/screens/login_screen.dart';
import 'package:forma_member/state/session_controller.dart';
import 'package:forma_member/state/session_scope.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/ui/ui.dart';

class _Session extends SessionController {
  final logins = <(String, String)>[];
  final changes = <(String, String)>[];
  final deletions = <String>[];
  String? deleteNotice;
  String? pickedLocale = 'unset';
  bool loggedOut = false;

  @override
  Future<void> login(String username, String password) async {
    logins.add((username, password));
    throw ApiException(401, 'Unauthorized');
  }

  @override
  Future<void> changePassword(String current, String next) async {
    changes.add((current, next));
    if (current == 'wrong') throw ApiException(400, 'Current password is wrong');
  }

  @override
  Future<void> deleteAccount(String password, {String? notice}) async {
    deletions.add(password);
    if (password == 'wrong') throw ApiException(400, 'Password is wrong');
    deleteNotice = notice;
    await logout(notice: notice);
  }

  @override
  Future<void> setLocale(String? code) async {
    pickedLocale = code;
    locale = code == null ? null : Locale(code);
    notifyListeners();
  }

  @override
  Future<void> logout({String? notice}) async => loggedOut = true;
}

Widget _app(SessionController session, Widget home, {String lang = 'en'}) => SessionScope(
      controller: session,
      child: MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: TenantTheme.build(FormaPalette.forma),
        home: home,
      ),
    );

void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('sign-in checks the username format, then shows a wrong password as an alert', (t) async {
    _tall(t);
    final s = _Session();
    await t.pumpWidget(_app(s, const LoginScreen()));
    await t.pumpAndSettle();

    await t.enterText(find.byType(TextFormField).at(0), 'ahmed');
    await t.enterText(find.byType(TextFormField).at(1), 'secret12');
    await t.tap(find.text('Sign In'));
    await t.pumpAndSettle();
    expect(s.logins, isEmpty);

    await t.enterText(find.byType(TextFormField).at(0), 'mindgym.1024');
    await t.tap(find.text('Sign In'));
    await t.pumpAndSettle();
    expect(s.logins, [('mindgym.1024', 'secret12')]);
    expect(find.byType(AppAlert), findsOneWidget);
  });

  testWidgets('change password: rules on the new one, server errors as an alert', (t) async {
    _tall(t);
    final s = _Session()..status = SessionStatus.signedIn;
    await t.pumpWidget(_app(s, const ChangePasswordScreen()));
    await t.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'wrong');
    await t.enterText(fields.at(1), 'short');
    await t.enterText(fields.at(2), 'short');
    await t.tap(find.text('Save password'));
    await t.pumpAndSettle();
    expect(s.changes, isEmpty);

    await t.enterText(fields.at(1), 'newpass12');
    await t.enterText(fields.at(2), 'newpass12');
    await t.tap(find.text('Save password'));
    await t.pumpAndSettle();
    expect(s.changes, [('wrong', 'newpass12')]);
    expect(find.widgetWithText(AppAlert, 'Current password is wrong'), findsOneWidget);
  });

  testWidgets('forced change has no back button and offers sign out', (t) async {
    final s = _Session()..status = SessionStatus.signedIn;
    await t.pumpWidget(_app(s, const ChangePasswordScreen(forced: true)));
    await t.pumpAndSettle();
    expect(find.byType(BackButton), findsNothing);
    await t.tap(find.text('Sign out'));
    expect(s.loggedOut, isTrue);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('account is list groups: details, settings, privacy, sign out ($lang)', (t) async {
      _tall(t);
      final s = _Session()
        ..status = SessionStatus.signedIn
        ..profile = MemberProfile.fromJson({
          'member': {'id': 'm1', 'name': 'Ahmed Mostafa', 'username': 'mindgym.1024', 'memberId': 1024, 'phone': '01012345678'},
          'subscriptions': [],
        });
      await t.pumpWidget(_app(s, const Scaffold(body: AccountTab()), lang: lang));
      await t.pumpAndSettle();

      expect(find.text('AM'), findsOneWidget);
      expect(find.text('mindgym.1024'), findsOneWidget);
      expect(find.byType(ListGroup), findsNWidgets(4));
      final l10n = lookupAppLocalizations(Locale(lang));
      expect(find.text(l10n.privacyPolicy), findsOneWidget);
      expect(find.text(l10n.deleteAccount), findsOneWidget);
      final phone = t.widget<ListRow>(find.widgetWithText(ListRow, '01012345678'));
      expect(phone.titleLtr, isTrue);
    });
  }

  testWidgets('the picture tile opens take / choose, and remove only when there is a picture', (t) async {
    _tall(t);
    MemberProfile profile(String? photoUrl) => MemberProfile.fromJson({
          'member': {'id': 'm1', 'name': 'Ahmed Mostafa', 'photoUrl': photoUrl},
          'subscriptions': [],
        });
    final s = _Session()
      ..status = SessionStatus.signedIn
      ..profile = profile(null);
    await t.pumpWidget(_app(s, const Scaffold(body: AccountTab())));
    await t.pumpAndSettle();
    expect(find.text('AM'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    await t.tap(find.text('AM'));
    await t.pumpAndSettle();
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose photo'), findsOneWidget);
    expect(find.text('Remove picture'), findsNothing);
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();

    // A picture that can't load (an expired link) shows the initials instead.
    s
      ..profile = profile('https://r2.test/mapp-1.jpg?sig')
      ..notifyListeners();
    await t.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('AM'), findsOneWidget);
    await t.tap(find.text('AM'));
    await t.pumpAndSettle();
    expect(find.text('Remove picture'), findsOneWidget);
  });

  testWidgets('language sheet marks the current choice and switches', (t) async {
    _tall(t);
    final s = _Session()..status = SessionStatus.signedIn;
    await t.pumpWidget(_app(s, const Scaffold(body: AccountTab())));
    await t.pumpAndSettle();

    await t.tap(find.text('Language'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await t.tap(find.text('العربية'));
    await t.pumpAndSettle();
    expect(s.pickedLocale, 'ar');
  });

  testWidgets('sign-in screen links the privacy policy', (t) async {
    _tall(t);
    await t.pumpWidget(_app(_Session(), const LoginScreen()));
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Privacy policy'), findsOneWidget);
  });

  testWidgets('delete account asks for the password and a confirmation, then signs out', (t) async {
    _tall(t);
    final s = _Session()..status = SessionStatus.signedIn;
    await t.pumpWidget(_app(s, const DeleteAccountScreen()));
    await t.pumpAndSettle();

    // No password: nothing is sent.
    await t.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await t.pumpAndSettle();
    expect(s.deletions, isEmpty);

    // Wrong password: confirmed, sent, shown as an alert, still signed in.
    await t.enterText(find.byType(TextFormField), 'wrong');
    await t.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await t.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Delete account'));
    await t.pumpAndSettle();
    expect(s.deletions, ['wrong']);
    expect(find.widgetWithText(AppAlert, 'Password is wrong'), findsOneWidget);
    expect(s.loggedOut, isFalse);

    // Cancel in the dialog sends nothing.
    await t.enterText(find.byType(TextFormField), 'gym2026pass');
    await t.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(s.deletions, ['wrong']);

    await t.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(TextButton, 'Delete account'));
    await t.pumpAndSettle();
    expect(s.deletions, ['wrong', 'gym2026pass']);
    expect(s.loggedOut, isTrue);
    expect(s.deleteNotice, 'Your account was deleted.');
  });
}
