import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_member/l10n/app_localizations.dart';
import 'package:forma_member/models/visit_progress.dart';
import 'package:forma_member/theme/forma_palette.dart';
import 'package:forma_member/theme/tenant_theme.dart';
import 'package:forma_member/widgets/progress_card.dart';

void main() {
  // Tuesday 8 Dec 2026; its week started Saturday 5 Dec.
  final now = DateTime(2026, 12, 8, 10);
  DateTime d(int month, int day) => DateTime(2026, month, day, 18);

  test('weeks in a row with a visit, this week included', () {
    final p = VisitProgress.from([d(12, 6), d(12, 1), d(11, 24), d(11, 10)], total: 4, now: now);
    expect(p.weekStreak, 3); // weeks of 5 Dec, 28 Nov, 21 Nov; 14 Nov empty
    expect(p.thisMonth, 2);
  });

  test('an empty week so far does not break the streak', () {
    expect(VisitProgress.from([d(12, 3), d(11, 27)], total: 2, now: now).weekStreak, 2);
  });

  test('a whole week with no visit breaks it', () {
    expect(VisitProgress.from([d(11, 25)], total: 1, now: now).weekStreak, 0);
  });

  test('Saturday starts a week, Friday ends it', () {
    // Fri 4 Dec and Sat 5 Dec are in different weeks.
    expect(VisitProgress.from([d(12, 4)], total: 1, now: DateTime(2026, 12, 5, 9)).weekStreak, 1);
    expect(VisitProgress.from([d(12, 5)], total: 1, now: DateTime(2026, 12, 11, 9)).weekStreak, 1);
  });

  test('badges and progress to the next one', () {
    expect(VisitProgress.from(const [], total: 0, now: now).nextMilestone, 10);
    final p = VisitProgress.from(const [], total: 18, now: now);
    expect(p.earned, 1);
    expect(p.nextMilestone, 25);
    expect(p.toNext, closeTo(8 / 15, 1e-9));
    final all = VisitProgress.from(const [], total: 1200, now: now);
    expect(all.nextMilestone, isNull);
    expect(all.toNext, 1);
  });

  test('month ring fills at the goal and stops there', () {
    expect(VisitProgress.from([d(12, 1), d(12, 2), d(12, 3)], total: 3, now: now).monthRing, closeTo(3 / 12, 1e-9));
    expect(VisitProgress.from(List.generate(20, (i) => d(12, 1)), total: 20, now: now).monthRing, 1);
  });

  for (final unlimited in [false, true]) {
    testWidgets('month ring ${unlimited ? 'hides' : 'shows'} the /12 goal (unlimited: $unlimited)', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: TenantTheme.build(FormaPalette.forma),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProgressCard(
                progress: VisitProgress.from([d(12, 1), d(12, 2)], total: 2, now: now),
                unlimited: unlimited,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('/12', findRichText: true), unlimited ? findsNothing : findsOneWidget);
    });
  }
}
