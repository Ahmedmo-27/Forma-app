import 'dart:convert';
import 'dart:ui' show Brightness, Color, Locale, PlatformDispatcher;

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/l10n.dart';
import '../models/app_config.dart';
import '../models/coaching.dart';
import '../models/member_actions.dart';
import '../models/member_profile.dart';
import '../models/visit_progress.dart';
import '../theme/forma_palette.dart';
import '../theme/forma_roles.dart';

/// The phone's home-screen widgets: next class and week streak, check-in pass, visits this month,
/// package, today's workout and quick buttons (android/.../FormaWidget.kt and PhoneWidgets.kt, ios/FormaWidget). The app hands it finished words in the member's language and the times they
/// stop being true, so the widget moves on by itself between app opens. Best effort: where there
/// is no native side (tests, desktop) nothing happens.
class PhoneWidget {
  static const _channel = MethodChannel('forma/phone_widget');

  /// The latest answers in this session; null until loaded, which leaves the widget's saved part alone.
  List<MyBooking>? _bookings;
  List<DateTime>? _visits;
  CoachingToday? _workout;

  void booked(MyBooking booking) {
    if (_bookings case final list?) _bookings = [...list.where((b) => b.id != booking.id), booking];
  }

  void cancelled(String bookingId) => _bookings = _bookings?.where((b) => b.id != bookingId).toList();

  Future<void> save({
    required String gym,
    required AppConfig config,
    required FormaPalette palette,
    Locale? locale,
    MemberProfile? profile,
    List<MyBooking>? bookings,
    List<DateTime>? visits,
    CoachingToday? workout,
  }) {
    _workout = workout ?? _workout;
    _bookings = bookings ?? _bookings;
    _visits = visits ?? _visits;
    final lang = (locale ?? PlatformDispatcher.instance.locale).languageCode == 'ar' ? 'ar' : 'en';
    return _call(
      'save',
      () => data(
        gym: gym,
        config: config,
        palette: palette,
        lang: lang,
        profile: profile,
        bookings: _bookings,
        visits: _visits,
        workout: _workout,
      ),
    );
  }

  /// Signed out: nothing of this member stays on the home screen.
  Future<void> clear() {
    _bookings = _visits = _workout = null;
    return _call('clear', () => null);
  }

  /// The section of the widget that opened the app, once; null when it was opened any other way.
  Future<String?> takeOpened() async {
    try {
      return await _channel.invokeMethod<String>('opened');
    } catch (_) {
      return null;
    }
  }

  Future<void> _call(String method, Map<String, String>? Function() args) async {
    try {
      await _channel.invokeMethod<void>(method, args());
    } catch (_) {}
  }

  /// What the native side stores: one JSON text per part. A part not known yet is left out.
  static Map<String, String> data({
    required String gym,
    required AppConfig config,
    required FormaPalette palette,
    required String lang,
    MemberProfile? profile,
    List<MyBooking>? bookings,
    List<DateTime>? visits,
    CoachingToday? workout,
  }) {
    final l10n = lookupAppLocalizations(Locale(lang));
    final roles = FormaRoles.derive(seed: palette.seed, background: palette.background, brightness: Brightness.light);
    final now = clock.now();
    final bookingOn = config.modules.booking && !config.isGuest;
    final streakOn = config.progress && !config.isGuest;
    final next = [...?bookings?.where((b) => b.isActive && b.endAt.isAfter(now))]
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
    final streakEnds = VisitProgress.streakEnds(visits ?? const []);
    return {
      'look': jsonEncode({
        'gym': gym.isEmpty ? 'Forma' : gym,
        'color': _hex(roles.primary),
        'ink': _hex(roles.onPrimary),
        'rtl': lang == 'ar',
        'nextClass': l10n.nextClass,
        'emptyTitle': bookingOn ? l10n.homeBookClass : '',
        'emptyHint': bookingOn ? l10n.homeBookClassHint : '',
        'startStreak': streakOn ? l10n.progressStartStreak : '',
      }),
      if (!bookingOn || bookings != null)
        'classes': jsonEncode([
          if (bookingOn)
            for (final b in next.take(10))
              {
                'name': b.name,
                'when': AppDates.dateTimeIn(lang, b.startAt),
                'until': b.endAt.millisecondsSinceEpoch,
              },
        ]),
      if (!streakOn || visits != null)
        'streak': jsonEncode({
          if (streakOn && streakEnds != null && streakEnds.isAfter(now)) ...{
            'text': '${VisitProgress.from(visits!, total: 0, now: now).weekStreak} ${l10n.progressWeekStreak}',
            'until': streakEnds.millisecondsSinceEpoch,
          },
        }),
      if (!streakOn || visits != null)
        'month': jsonEncode({
          'color': _hex(roles.surface),
          'ink': _hex(roles.ink),
          'accent': _hex(roles.primaryInk),
          if (!streakOn)
            'empty': config.isGuest ? l10n.noMemberIdYet : l10n.phoneWidgetOff
          else ...{
            'label': l10n.progressThisMonth,
            'count': VisitProgress.from(visits!, total: 0, now: now).thisMonth,
            'until': DateTime(now.year, now.month + 1).millisecondsSinceEpoch,
            // Unlimited check-ins have no goal to count against, as on Home.
            'goal': profile?.currentSubscription?.unlimitedVisits ?? false ? 0 : VisitProgress.monthGoal,
          },
        }),
      if (config.isGuest || !config.modules.coaching || workout != null)
        'workout': jsonEncode({
          'color': _hex(roles.primary),
          'glow': _hex(roles.brandGradient.colors.last),
          'ink': _hex(roles.onPrimary),
          'accent': _hex(roles.onPrimary),
          if (config.isGuest)
            'empty': l10n.noMemberIdYet
          else if (!config.modules.coaching)
            'empty': l10n.phoneWidgetOff
          else if (!workout!.workout.available)
            'empty': planReasonText(l10n, workout.workout.reason)
          else ...{
            'label': l10n.phoneWidgetWorkout,
            'setsLabel': l10n.coachingSetsDone,
            'stale': l10n.phoneWidgetWorkoutStale,
            'days': _week(workout, l10n, lang),
          },
        }),
      'actions': jsonEncode({
        'color': _hex(roles.surface),
        'ink': _hex(roles.ink),
        'accent': _hex(roles.primary),
        'onAccent': _hex(roles.onPrimary),
        // Sections of home_shell.dart; its rules for opening them. The phones pick the icon by section.
        if (_actions(config, profile, l10n) case final actions when actions.isNotEmpty)
          'items': [for (final (section, label) in actions) {'section': section, 'label': label}]
        else
          'empty': l10n.noMemberIdYet,
      }),
      if (profile != null) ...{
        'pass': jsonEncode(_pass(profile.member.checkInCode, roles, l10n)),
        'package': jsonEncode(_package(profile.currentSubscription, roles, l10n, lang)),
      },
    };
  }

  static List<(String, String)> _actions(AppConfig config, MemberProfile? profile, AppLocalizations l10n) => [
    if (!config.isGuest && (profile == null || (profile.member.checkInCode ?? '').isNotEmpty)) ('qr', l10n.phoneWidgetMyQr),
    if (!config.isGuest) ('scan', l10n.phoneWidgetScan),
    if (config.modules.catalog && config.hasSchedule)
      ('schedule', config.modules.booking ? l10n.bookClass : l10n.tabSchedule),
    if (config.modules.coaching && !config.isGuest) ('workout', l10n.coachingWorkout),
  ];

  /// Today with its ticks, then the next six days as the plan has them, so the widget moves on at midnight.
  static List<Map<String, Object>> _week(CoachingToday today, AppLocalizations l10n, String lang) {
    final w = today.workout;
    final first = DateKey.parse(today.date);
    final last = w.plan?.endDate;
    final out = <Map<String, Object>>[];
    for (var i = 0; i < 7; i++) {
      final date = DateTime(first.year, first.month, first.day + i);
      if (i > 0 && last != null && date.isAfter(last)) break; // The plan is over by then.
      final day = i == 0 ? w.day : null;
      // The server's rule: the first day of the plan that has this weekday (0 = Sunday).
      final planned = i == 0 ? null : w.days.where((d) => d.weekdays.contains(date.weekday % 7)).firstOrNull;
      final (done, total) = day != null ? (w.ticks.doneCount(day), day.setCount) : (0, planned?.setCount ?? 0);
      final rest = day == null && planned == null;
      out.add({
        'name': rest ? l10n.coachingRestDay : day?.name ?? planned!.name,
        'detail': rest
            ? l10n.phoneWidgetRest
            : total > 0 && done == total
            ? l10n.coachingWorkoutDone
            : l10n.coachingExerciseCount(day?.exercises.length ?? planned!.exerciseCount),
        'done': done,
        'total': total,
        'day': AppDates.weekdayLetterIn(lang, date),
        'rest': rest,
        'until': DateTime(date.year, date.month, date.day + 1).millisecondsSinceEpoch,
      });
    }
    return out;
  }

  /// The check-in code as rows of 0 and 1, so neither phone needs its own QR code maker.
  static Map<String, Object> _pass(String? code, FormaRoles roles, AppLocalizations l10n) {
    if (code == null || code.isEmpty) return {'empty': l10n.noMemberIdYet};
    final qr = QrImage(QrCode.fromData(data: code, errorCorrectLevel: QrErrorCorrectLevel.L));
    final side = Iterable<int>.generate(qr.moduleCount);
    return {
      'ink': _hex(roles.bar),
      'code': '#$code',
      'label': l10n.showAtReception,
      'rows': [for (final y in side) side.map((x) => qr.isDark(y, x) ? '1' : '0').join()],
    };
  }

  /// Same numbers as Home's package block. The days left change daily, so the widget counts them to 'end'.
  static Map<String, Object> _package(Subscription? sub, FormaRoles roles, AppLocalizations l10n, String lang) {
    final upcoming = sub?.status == SubscriptionStatus.upcoming;
    final (start, end) = (sub?.startDate, sub?.endDate);
    return {
      'color': _hex(roles.bar),
      'ink': _hex(roles.onBar),
      'accent': _hex(roles.barSel),
      if (sub == null)
        'empty': l10n.noActivePackage
      else ...{
        'name': sub.packageName,
        'detail': upcoming && start != null
            ? l10n.startsOn(AppDates.dateIn(lang, start))
            : end != null
            ? l10n.endsOn(AppDates.dateIn(lang, end))
            : '',
        if (!sub.unlimitedVisits) ...{
          'left': sub.sessionsLeft ?? 0,
          'limit': sub.sessionLimit!,
          'leftLabel': l10n.statSessionsLeft,
        },
        if (end != null && !upcoming) ...{
          'start': (start ?? end).millisecondsSinceEpoch,
          'end': end.millisecondsSinceEpoch,
          'daysLabel': l10n.statDaysLeft,
        },
      },
    };
  }

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
