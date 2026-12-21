import 'dart:async';
import 'dart:math' show max;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../core/coaching_api.dart';
import '../../core/push_service.dart';
import '../../core/screen_awake.dart';
import '../../help/tour_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../state/session_scope.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_type.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import 'coaching_charts.dart';
import 'coaching_screen.dart';
import 'meal_card.dart';
import 'exercise_detail_sheet.dart';
import 'workout_card.dart';

/// Today's workout and meals with ticks. The member can step back up to 7 days to fill in what they missed.
/// Ticks save on their own a moment after the last change, and wait on the phone when there is no signal.
class TodayView extends StatefulWidget {
  const TodayView({super.key, required this.api, this.tourPrefix = 'coachingTab'});

  final CoachingApi api;

  /// Tour key prefix, from [CoachingHome].
  final String tourPrefix;

  @override
  State<TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<TodayView> {
  static const _saveDelay = Duration(milliseconds: 700);

  CoachingToday? _data;
  bool _offline = false;
  bool _loading = true;
  Object? _error;

  /// Another day is loading; the old one stays on screen, dimmed and locked.
  bool _moving = false;

  /// The day asked for ("YYYY-MM-DD"), or null for the gym's today.
  String? _date;

  /// A workout day picked on a rest day.
  String? _dayKey;

  Timer? _workoutSave;
  Timer? _mealSave;
  bool _toldOffline = false;

  /// Bumped on every load, so set rows rebuild their text fields from fresh data.
  int _generation = 0;

  // Rest timer. It counts to a fixed end: the ticker stops while the phone is locked, the time does not.
  Timer? _restTicker;
  DateTime _restEnd = DateTime(0);
  late final AppLifecycleListener _lifecycle;

  /// Its own notifier, so a tick redraws the rest bar and not the whole workout.
  final _restLeft = ValueNotifier(0);

  /// The whole rest in seconds, for the ring.
  int _restTotal = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _tickRest,
      // iPhone: the lock screen says when the rest is over; on screen, the rest bar does.
      onHide: () {
        if (!_restHeld || !mounted) return;
        final l10n = context.l10n;
        _restPush?.scheduleRestOver(end: _restEnd, title: l10n.restOverTitle, body: l10n.restOverBody);
      },
      onShow: () => _restPush?.cancelRestOver(),
    );
    _load();
  }

  @override
  void dispose() {
    _saveWaiting();
    _lifecycle.dispose();
    _endRest();
    _restLeft.dispose();
    super.dispose();
  }

  /// Sends ticks still waiting for their delay, for the day on screen now (before it is left).
  void _saveWaiting() {
    if (_workoutSave?.isActive ?? false) _saveWorkout();
    if (_mealSave?.isActive ?? false) _saveMeals();
    _workoutSave?.cancel();
    _mealSave?.cancel();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _data == null;
      _error = null;
    });
    final (date, dayKey) = (_date, _dayKey);
    // An answer for a day that has since been left is dropped.
    bool current() => mounted && date == _date && dayKey == _dayKey;
    try {
      final result = await widget.api.today(date: date, dayKey: dayKey);
      if (!current()) return;
      setState(() {
        _moving = false;
        _data = result.today;
        _generation++;
        _offline = result.offline;
        _loading = false;
      });
    } catch (e) {
      if (!current()) return;
      setState(() {
        // Keeping the old day here would look like the new one.
        if (_moving) _data = null;
        _moving = false;
        _error = e;
        _loading = false;
      });
    }
  }

  void _goTo(String? date) {
    AppHaptics.tick();
    _saveWaiting();
    setState(() {
      _date = date;
      _dayKey = null;
      _moving = true;
    });
    _load();
  }

  void _pickDay(String key) {
    _saveWaiting();
    setState(() {
      _dayKey = key;
      _moving = true;
    });
    _load();
  }

  void _workoutChanged() {
    setState(() {});
    _workoutSave?.cancel();
    _workoutSave = Timer(_saveDelay, _saveWorkout);
  }

  void _mealsChanged() {
    setState(() {});
    _mealSave?.cancel();
    _mealSave = Timer(_saveDelay, _saveMeals);
  }

  Future<void> _saveWorkout() async {
    final d = _data;
    final w = d?.workout;
    if (d == null || w == null || w.plan == null || w.day == null) return;
    final api = widget.api;
    await _handle(api.saveWorkout(plan: w.plan!, dayKey: w.day!.key, date: d.date, ticks: w.ticks));
    if (d.date == d.today) api.onToday?.call(d);
  }

  Future<void> _saveMeals() async {
    final d = _data;
    final n = d?.nutrition;
    if (d == null || n == null || n.plan == null || n.dayType == null) return;
    await _handle(widget.api.saveNutrition(plan: n.plan!, dayTypeKey: n.dayType!.key, date: d.date, ticks: n.ticks));
  }

  Future<void> _handle(Future<SaveOutcome> save) async {
    try {
      final outcome = await save;
      if (!mounted) return;
      if (outcome == SaveOutcome.queued && !_toldOffline) {
        _toldOffline = true;
        showActionSnack(context, context.l10n.coachingSavedOffline);
      } else if (outcome == SaveOutcome.rejected) {
        showActionSnack(context, context.l10n.coachingPlanUpdated);
        _load();
      } else if (outcome == SaveOutcome.saved) {
        _toldOffline = false;
      }
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  void _setDone(PlanExercise exercise) {
    final w = _data?.workout;
    if (w?.day case final day? when w!.ticks.doneCount(day) == day.setCount) {
      AppHaptics.success();
      _stopRest(); // Nothing left to rest for.
      return;
    }
    _startRest(exercise);
  }

  void _startRest(PlanExercise exercise) {
    final secs = exercise.restSec ?? 0;
    if (secs <= 0) return;
    _restTicker?.cancel();
    _restEnd = clock.now().add(Duration(seconds: secs));
    _restTotal = secs;
    _restLeft.value = secs;
    _restTicker = Timer.periodic(const Duration(seconds: 1), (_) => _tickRest());
    // The screen stays on while resting, and the lock screen counts down too.
    if (!_restHeld) ScreenAwake.hold();
    _restHeld = true;
    final l10n = context.l10n;
    _restPush = SessionScope.read(context).push..showRest(
      end: _restEnd,
      channelName: l10n.restChannelName,
      title: l10n.restNotifTitle,
      body: l10n.restNotifBody,
    );
  }

  bool _restHeld = false;

  /// Kept from the start of the rest: [dispose] may not look up the session.
  PushService? _restPush;

  /// Stops the ticker and gives back the screen and the notification.
  void _endRest() {
    _restTicker?.cancel();
    if (!_restHeld) return;
    _restHeld = false;
    ScreenAwake.release();
    _restPush?.cancelRest();
  }

  void _tickRest() {
    if (!(_restTicker?.isActive ?? false)) return;
    final left = _restEnd.difference(clock.now());
    _restLeft.value = max(0, (left.inMilliseconds / 1000).ceil());
    if (_restLeft.value > 0) return;
    _endRest();
    // One that ended while the phone was away closes quietly.
    if (left > const Duration(seconds: -2)) AppHaptics.alert();
  }

  void _stopRest() {
    _endRest();
    _restLeft.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = _data;
    Widget body;
    if (_loading && d == null) {
      body = ListView(padding: const EdgeInsetsDirectional.all(AppSpace.gutter), children: const [
        Center(child: Skeleton.line(width: 140)),
        SizedBox(height: AppSpace.s24),
        SkeletonList.cards(height: 160),
      ]);
    } else if (d == null) {
      body = ListView(
        children: [
          EmptyState(
            icon: Icons.cloud_off_outlined,
            message: _error == null ? l10n.loadFailed : actionErrorText(context, _error!),
            actionLabel: l10n.tryAgain,
            onAction: _load,
          ),
        ],
      );
    } else if (!d.hasAnyPlan) {
      body = ListView(
        children: [EmptyState(icon: Icons.fitness_center, title: l10n.coachingTab, message: planReasonText(l10n, d.workout.reason))],
      );
    } else {
      body = _content(context, d);
    }
    return Stack(
      children: [
        RefreshIndicator(onRefresh: _load, child: FadeIn(key: ValueKey(d != null), child: StaleContent(stale: _moving, child: body))),
        PositionedDirectional(
          start: AppSpace.gutter,
          end: AppSpace.gutter,
          bottom: AppSpace.gutter,
          child: ValueListenableBuilder<int>(
            valueListenable: _restLeft,
            builder: (context, left, _) => AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.base),
              switchInCurve: AppMotion.ease,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, shown) => SlideTransition(
                position: shown.drive(Tween(begin: const Offset(0, 1), end: Offset.zero)),
                child: FadeTransition(opacity: shown, child: child),
              ),
              child: left > 0
                  ? _RestBar(key: const ValueKey('rest'), secondsLeft: left, total: _restTotal, onSkip: _stopRest)
                  : const SizedBox.shrink(key: ValueKey('none')),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context, CoachingToday d) {
    final l10n = context.l10n;
    final w = d.workout;
    final n = d.nutrition;
    final earliest = DateKey.add(d.today, -CoachingLimits.pastDays);
    return ListView(
      // Build it all so tours can spotlight the meals under a long workout.
      scrollCacheExtent: const ScrollCacheExtent.pixels(5000),
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s64 * 2), // Clears the rest bar.
      children: [
        _DayStrip(
          key: TourKeys.of('${widget.tourPrefix}_days'),
          date: d.date,
          isToday: d.date == d.today,
          onPrevious: d.date.compareTo(earliest) > 0 ? () => _goTo(DateKey.add(d.date, -1)) : null,
          onNext: d.date.compareTo(d.today) < 0 ? () => _goTo(DateKey.add(d.date, 1) == d.today ? null : DateKey.add(d.date, 1)) : null,
          onToday: d.date == d.today ? null : () => _goTo(null),
        ),
        if (_offline) ...[
          const SizedBox(height: AppSpace.s8),
          AppAlert(tone: Tone.info, icon: Icons.cloud_off_outlined, message: l10n.coachingOfflineData),
        ],
        SectionHeader(l10n.coachingWorkout),
        ..._workout(context, d, w),
        SectionHeader(l10n.coachingMeals),
        ..._meals(context, n),
      ],
    );
  }

  List<Widget> _workout(BuildContext context, CoachingToday d, WorkoutToday w) {
    final l10n = context.l10n;
    if (!w.available) return [AppAlert(tone: Tone.neutral, message: planReasonText(l10n, w.reason))];
    final day = w.day;
    if (day == null) {
      return [
        SurfaceCard(
          key: TourKeys.of('${widget.tourPrefix}_rest'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.coachingRestDay, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpace.s4),
              Text(l10n.coachingRestDayHint),
              if (w.days.isNotEmpty) ...[
                const SizedBox(height: AppSpace.s12),
                Text(l10n.coachingPickDay, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: AppSpace.s8),
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [for (final s in w.days) OutlinedButton(onPressed: () => _pickDay(s.key), child: Text(s.name))],
                ),
              ],
            ],
          ),
        ),
      ];
    }
    final done = w.ticks.doneCount(day);
    final total = day.setCount;
    return [
      Text(day.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      if (day.notes.isNotEmpty) Text(day.notes, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpace.s8),
      Stat(value: '$done', total: '$total', label: l10n.coachingSetsDone, size: StatSize.sm),
      const SizedBox(height: AppSpace.s8),
      SegmentedBar(total: total, filled: done, semanticLabel: l10n.coachingSetsDone),
      LateContent(
        children: [
          if (total > 0 && done == total) ...[
            const SizedBox(height: AppSpace.s12),
            AppAlert(tone: Tone.success, icon: Icons.emoji_events_outlined, message: l10n.coachingWorkoutDone),
          ],
        ],
      ),
      for (var i = 0; i < day.exercises.length; i++) ...[
        const SizedBox(height: AppSpace.s12),
        KeyedSubtree(
          key: i == 0 ? TourKeys.of('${widget.tourPrefix}_exercise') : null,
          child: ExerciseCard(
            key: ValueKey('ex-$_generation-${d.date}-${day.key}-$i'),
            index: i,
            exercise: day.exercises[i],
            ticks: w.ticks,
            onChanged: _workoutChanged,
            onSetDone: _setDone,
            onOpenDetail: (ex) => showExerciseDetail(context, widget.api, ex),
          ),
        ),
      ],
    ];
  }

  List<Widget> _meals(BuildContext context, NutritionToday n) {
    final l10n = context.l10n;
    if (!n.available) return [AppAlert(tone: Tone.neutral, message: planReasonText(l10n, n.reason))];
    final day = n.dayType;
    if (day == null) return [AppAlert(tone: Tone.neutral, message: l10n.coachingPlanHidden)];
    final eaten = n.ticks.eaten(day);
    return [
      Text(day.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: AppSpace.s8),
      SurfaceCard(
        key: TourKeys.of('${widget.tourPrefix}_rings'),
        child: MacroRings(eaten: eaten, targets: day.targets, tolerancePct: n.tolerancePct),
      ),
      const SizedBox(height: AppSpace.s8),
      Stat(value: '${n.ticks.mealsDone(day)}', total: '${day.meals.length}', label: l10n.coachingMealsDone, size: StatSize.sm),
      for (var i = 0; i < day.meals.length; i++) ...[
        const SizedBox(height: AppSpace.s12),
        MealCard(
          key: i == 0 ? TourKeys.of('${widget.tourPrefix}_meal') : null,
          index: i, meal: day.meals[i], ticks: n.ticks, onChanged: _mealsChanged,
        ),
      ],
    ];
  }
}

/// How far back the member may tick (the server enforces the same).
abstract final class CoachingLimits {
  static const pastDays = 7;
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({super.key, required this.date, required this.isToday, this.onPrevious, this.onNext, this.onToday});

  final String date;
  final bool isToday;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = FormaRoles.of(context);
    return Row(
      children: [
        IconButton(tooltip: l10n.coachingPreviousDay, onPressed: onPrevious, icon: const Icon(Icons.chevron_left)),
        Expanded(
          child: Column(
            children: [
              Text(
                isToday ? l10n.coachingToday : AppDates.day(context, DateKey.parse(date)),
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (isToday)
                Text(
                  AppDates.day(context, DateKey.parse(date)),
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: r.muted),
                )
              else if (onToday != null)
                TextButton(onPressed: onToday, child: Text(l10n.coachingBackToToday)),
            ],
          ),
        ),
        IconButton(tooltip: l10n.coachingNextDay, onPressed: onNext, icon: const Icon(Icons.chevron_right)),
      ],
    );
  }
}

/// The rest between sets: a ring that empties a step each second, and beats for the last three.
class _RestBar extends StatelessWidget {
  const _RestBar({super.key, required this.secondsLeft, required this.total, required this.onSkip});

  static const _ringSize = 80.0;

  final int secondsLeft;
  final int total;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final m = secondsLeft ~/ 60;
    final s = (secondsLeft % 60).toString().padLeft(2, '0');
    final ending = secondsLeft <= 3;
    return Material(
      // The nav bar's colours: a dark band with a readable gym colour, for every gym and mode.
      color: r.bar,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: r.borderStrong),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                label: '${l10n.coachingRestTimer} $m:$s',
                excludeSemantics: true,
                child: Row(
                  children: [
                    // Moves for a moment on each tick, not all the time: still frames between ticks save battery.
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: total <= 0 ? 0 : (secondsLeft / total).clamp(0, 1).toDouble()),
                      duration: AppMotion.of(context, AppMotion.base),
                      curve: AppMotion.ease,
                      builder: (_, value, child) => CustomPaint(
                        painter: RingPainter(progress: value, track: r.onBar.withValues(alpha: .2), color: r.barSel),
                        child: child,
                      ),
                      child: SizedBox.square(
                        dimension: _ringSize,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey(ending ? secondsLeft : 0),
                            tween: Tween(begin: ending ? 1.4 : 1, end: 1),
                            duration: AppMotion.of(context, AppMotion.slow),
                            curve: AppMotion.ease,
                            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                            child: FittedBox(
                              child: Text('$m:$s', style: ScoreText.time.copyWith(color: r.onBar)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s16),
                    Expanded(
                      child: Text(
                        l10n.coachingRestTimer,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: r.onBar, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(foregroundColor: r.onBar),
              child: Text(l10n.coachingSkip),
            ),
          ],
        ),
      ),
    );
  }
}
