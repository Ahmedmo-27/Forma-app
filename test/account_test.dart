import 'dart:typed_data';
import 'dart:ui' as ui;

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
import 'package:forma_member/screens/photo_screens.dart';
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
  final photos = <List<int>>[];
  ApiException? uploadError;
  ApiException loginError = ApiException(401, 'Unauthorized');

  @override
  Future<void> login(String username, String password) async {
    logins.add((username, password));
    throw loginError;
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
  Future<void> uploadPhoto({required List<int> bytes, required String filename}) async {
    photos.add(bytes);
    if (uploadError != null) throw uploadError!;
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
      expect(find.byType(ListGroup), findsNWidgets(5)); // News, details, settings, privacy, sign out.
      final l10n = lookupAppLocalizations(Locale(lang));
      expect(find.text(l10n.newsTitle), findsOneWidget);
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
    expect(find.text('View picture'), findsNothing);
    expect(find.text('Crop or rotate'), findsNothing);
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
    expect(find.text('Crop or rotate'), findsOneWidget);
    await t.tap(find.text('View picture'));
    await t.pumpAndSettle();
    expect(find.byType(PhotoViewScreen), findsOneWidget);
  });

  for (final screen in const [Size(400, 800), Size(360, 640), Size(640, 360)]) {
    testWidgets('the editor rotates and crops to a square, and keeps the edit when saving fails ($screen)', (t) async {
      t.view
        ..physicalSize = screen
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // Wide picture: left half red, right half blue.
      final source = await t.runAsync(() async {
        final rec = ui.PictureRecorder();
        Canvas(rec)
          ..drawRect(const Rect.fromLTWH(0, 0, 100, 100), Paint()..color = const Color(0xFFFF0000))
          ..drawRect(const Rect.fromLTWH(100, 0, 100, 100), Paint()..color = const Color(0xFF0000FF));
        final img = await rec.endRecording().toImage(200, 100);
        return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      });
      final s = _Session()
        ..status = SessionStatus.signedIn
        ..uploadError = ApiException(500, 'Could not save the picture. Try again.');
      await t.pumpWidget(_app(s, PhotoEditScreen(load: () async => source!)));
      Future<void> settle() async {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await t.pump(const Duration(milliseconds: 300));
        await t.pump(const Duration(milliseconds: 300));
      }

      await settle();
      await t.tap(find.text('Rotate'));
      await t.pump();
      await t.tap(find.text('Save'));
      await settle();
      expect(s.photos, hasLength(1));
      expect(find.text('Could not save the picture. Try again.'), findsOneWidget);
      expect(find.byType(PhotoEditScreen), findsOneWidget);

      final (w, h, top, bottom) = (await t.runAsync(() async {
        final img = await decodeImageFromList(Uint8List.fromList(s.photos.single));
        final px = (await img.toByteData())!;
        Color at(int x, int y) {
          final o = (y * img.width + x) * 4;
          return Color.fromARGB(255, px.getUint8(o), px.getUint8(o + 1), px.getUint8(o + 2));
        }

        return (img.width, img.height, at(400, 100), at(400, 700));
      }))!;
      expect((w, h), (768, 768));
      // A quarter turn clockwise puts the left half on top; the crop starts centred.
      expect(top, const Color(0xFFFF0000));
      expect(bottom, const Color(0xFF0000FF));
    });
  }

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

  testWidgets('no connection at sign-in reads in the app language, not the client English', (t) async {
    _tall(t);
    final s = _Session()..loginError = ApiException(0, 'Could not reach the server. Check your connection and try again.');
    await t.pumpWidget(_app(s, const LoginScreen(), lang: 'ar'));
    await t.pumpAndSettle();
    final ar = lookupAppLocalizations(const Locale('ar'));
    await t.enterText(find.byType(TextFormField).at(0), 'mindgym.1024');
    await t.enterText(find.byType(TextFormField).at(1), 'secret12');
    await t.tap(find.text(ar.signIn));
    await t.pumpAndSettle();
    expect(find.widgetWithText(AppAlert, ar.errNoConnection), findsOneWidget);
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
