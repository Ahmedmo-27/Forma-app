import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/models/app_config.dart';
import 'package:forma_member/models/attendance.dart';
import 'package:forma_member/screens/home_tab.dart';
import 'package:forma_member/widgets/progress_card.dart';

import 'support/demo_session.dart';

class _Session extends DemoSession {
  _Session({required bool progress}) {
    appConfig = AppConfig(modules: appConfig.modules, progress: progress);
  }
  int attendanceCalls = 0;

  @override
  Future<AttendancePage> attendance({int page = 1, int limit = 20}) {
    attendanceCalls++;
    return super.attendance(page: page, limit: limit);
  }
}

void main() {
  test('progress is on unless the server says off', () {
    expect(AppConfig.fromJson({}).progress, isTrue);
    expect(AppConfig.fromJson({'progress': false}).progress, isFalse);
    expect(AppConfig.fromJson(AppConfig.fromJson({'progress': false}).toJson()).progress, isFalse);
  });

  testWidgets('the badges fit 200% text', (t) async {
    t.view.physicalSize = const Size(390, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(demoApp(_Session(progress: true), const Scaffold(body: HomeTab()), textScale: 2));
    await t.pumpAndSettle();
    expect(find.byType(ProgressCard), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final on in [true, false]) {
    testWidgets('Home ${on ? 'shows' : 'hides'} Your progress when the gym has it ${on ? 'on' : 'off'}', (t) async {
      // Tall enough that all of Home is built without scrolling.
      t.view.physicalSize = const Size(390, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final session = _Session(progress: on);
      await t.pumpWidget(demoApp(session, const Scaffold(body: HomeTab())));
      await t.pumpAndSettle();

      expect(find.byType(ProgressCard, skipOffstage: false), on ? findsOneWidget : findsNothing);
      expect(find.text('YOUR PROGRESS', skipOffstage: false), on ? findsOneWidget : findsNothing);
      expect(session.attendanceCalls, on ? greaterThan(0) : 0);
    });
  }
}
