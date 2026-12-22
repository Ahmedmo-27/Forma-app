import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/health_sync.dart';
import '../core/phone_health.dart';
import '../help/help_page.dart';
import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/coaching.dart' show DateKey;
import '../models/health.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import '../widgets/catalog_widgets.dart' show formatAmount;

/// My health: steps, sleep, heart rate, calories and workouts from the member's watch, through Apple Health
/// or Health Connect. Opened from Account.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  HealthSync? _sync;
  late String _memberId;
  HealthAccess? _access;
  bool _connected = false;
  List<HealthDay>? _days;
  Object? _error;
  bool _busy = false;

  /// The phone is being read: no data yet does not mean there is none.
  bool _reading = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from the store or the phone's settings: access may have changed.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_busy) _load();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sync != null) return;
    final session = SessionScope.read(context);
    _sync = session.health;
    _memberId = session.profile?.member.id ?? '';
    _load();
  }

  /// What Forma saved first, then the newest from the phone.
  Future<void> _load() async {
    final sync = _sync!;
    try {
      final access = await sync.phone.access();
      final connected = await sync.isConnected(_memberId);
      if (!mounted) return;
      setState(() {
        _access = access;
        _connected = connected;
        _error = null;
        _reading = connected && access == HealthAccess.ready;
      });
      if (!connected) return;
      if (_days == null) {
        final saved = await sync.saved();
        if (!mounted) return;
        setState(() => _days = saved);
      }
      if (access != HealthAccess.ready) return;
      final fresh = await sync.sync(_memberId);
      if (!mounted) return;
      setState(() {
        _reading = false;
        if (fresh != null) _days = fresh;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reading = false;
        _error = e;
      });
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect() => _run(() async {
    if (_access == HealthAccess.needsApp) return _sync!.phone.install();
    final ok = await _sync!.connect(_memberId);
    if (!mounted) return;
    if (!ok) return showActionSnack(context, context.l10n.healthNotAllowed, error: true);
    await _load();
  });

  Future<void> _disconnect() async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      context,
      title: l10n.healthDisconnectQuestion,
      body: l10n.healthDisconnectBody,
      confirmLabel: l10n.healthDisconnect,
    );
    if (!ok || !mounted) return;
    await _run(() async {
      await _sync!.disconnect(_memberId);
      if (!mounted) return;
      setState(() {
        _connected = false;
        _days = null;
        _error = null;
      });
      showActionSnack(context, l10n.healthDisconnected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final List<Widget> children;
    if (_access == null) {
      children = [_error == null ? const SkeletonList() : _failed(context)];
    } else if (!_connected) {
      children = _intro(context);
    } else if (_days == null || (_days!.isEmpty && _reading)) {
      children = [_error == null ? const SkeletonList() : _failed(context)];
    } else {
      children = _data(context, _days!);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthTitle), actions: const [HelpButton(tab: 'health')]),
      body: PageWidth(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s32),
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _failed(BuildContext context) => EmptyState(
    icon: Icons.cloud_off_outlined,
    message: actionErrorText(context, _error!),
    actionLabel: context.l10n.tryAgain,
    onAction: _load,
  );

  static bool get _iphone => defaultTargetPlatform == TargetPlatform.iOS;
  static String get _hub => _iphone ? 'Apple Health' : 'Health Connect';

  List<Widget> _intro(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    Widget point(IconData icon, String body) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: r.primaryInk),
          const SizedBox(width: AppSpace.s12),
          Expanded(child: Text(body, style: text.bodyMedium?.copyWith(height: 1.5))),
        ],
      ),
    );
    if (_access == HealthAccess.unavailable) {
      return [EmptyState(icon: Icons.watch_off_outlined, message: l10n.healthUnavailable)];
    }
    return [
      SurfaceCard(
        key: TourKeys.of('healthConnect'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.healthConnectTitle, style: text.titleLarge),
            const SizedBox(height: AppSpace.s12),
            point(Icons.watch_outlined, l10n.healthPointReads(_hub)),
            point(Icons.sync, l10n.healthPointWatchApp(_hub)),
            point(Icons.lock_outline, l10n.healthPointPrivate),
            point(Icons.delete_outline, l10n.healthPointDelete),
            if (_access == HealthAccess.needsApp) ...[
              AppAlert(tone: Tone.warning, message: l10n.healthNeedsApp),
              const SizedBox(height: AppSpace.s12),
            ],
            FilledButton(
              onPressed: _busy ? null : _connect,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
              child: Text(_access == HealthAccess.needsApp ? l10n.healthInstall : l10n.healthConnectAction),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _data(BuildContext context, List<HealthDay> days) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final workouts = [for (final d in days) ...d.workouts];
    final sources = {for (final d in days) ...d.sources};
    final synced = days.map((d) => d.syncedAt).nonNulls.fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    return [
      if (_access != HealthAccess.ready) ...[
        AppAlert(
          tone: Tone.warning,
          message: _access == HealthAccess.notAllowed ? l10n.healthNotAllowed : l10n.healthNeedsApp,
          actionLabel: _access == HealthAccess.unavailable ? null : l10n.healthAllow,
          onAction: _busy ? null : _connect,
        ),
        const SizedBox(height: AppSpace.s12),
      ],
      if (_error != null) ...[
        AppAlert(
          tone: Tone.warning,
          message: actionErrorText(context, _error!),
          actionLabel: l10n.tryAgain,
          onAction: _load,
        ),
        const SizedBox(height: AppSpace.s12),
      ],
      if (days.isEmpty)
        EmptyState(icon: Icons.watch_outlined, message: l10n.healthNoData(_hub))
      else ...[
        _DayCard(day: days.first),
        const SizedBox(height: AppSpace.gapSection),
        _StepsWeek(days: days),
        if (workouts.isNotEmpty)
          ListGroup(
            header: l10n.healthWorkouts,
            children: [
              for (final w in workouts.take(10))
                ListRow(
                  icon: Icons.fitness_center,
                  title: _workoutName(l10n, w.type),
                  subtitle: [
                    AppDates.dateTime(context, w.startAt),
                    l10n.healthMinutes(w.minutes),
                    if (w.kcal != null) l10n.healthKcal(w.kcal!),
                  ].join(' · '),
                ),
            ],
          ),
        const SizedBox(height: AppSpace.s16),
        Text(
          [
            l10n.healthFrom(sources.isEmpty ? _hub : AppDates.list(context, sources)),
            if (synced != null) l10n.healthSynced(AppDates.dateTime(context, synced)),
          ].join('\n'),
          style: text.bodySmall?.copyWith(color: r.muted, height: 1.5),
        ),
      ],
      const SizedBox(height: AppSpace.s24),
      Text(l10n.healthPointPrivate, style: text.bodySmall?.copyWith(color: r.muted, height: 1.5)),
      const SizedBox(height: AppSpace.s12),
      ListGroup(
        children: [
          ListRow(
            icon: Icons.link_off,
            iconColor: r.error,
            title: l10n.healthDisconnect,
            titleColor: r.error,
            onTap: _busy ? null : _disconnect,
          ),
        ],
      ),
    ];
  }
}

/// The newest day with data. A dash where the watch gave nothing: that is not zero.
class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final HealthDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sleep = day.sleepMinutes;
    Stat stat(String? value, String label) => Stat(value: value ?? '–', label: label, size: StatSize.sm);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day.date == DateKey.of(DateTime.now()) ? l10n.healthToday : AppDates.day(context, day.day),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpace.s16),
          Stat(value: day.steps == null ? '–' : formatAmount(day.steps!), label: l10n.healthSteps),
          const SizedBox(height: AppSpace.s20),
          Wrap(
            spacing: AppSpace.s32,
            runSpacing: AppSpace.s16,
            children: [
              stat(sleep == null ? null : '${sleep ~/ 60}:${(sleep % 60).toString().padLeft(2, '0')}', l10n.healthSleep),
              stat(day.activeKcal?.toString(), l10n.healthActiveKcal),
              stat(day.avgHeartRate?.toString(), l10n.healthHeartRate),
              if (day.restingHeartRate != null) stat('${day.restingHeartRate}', l10n.healthRestingHeartRate),
            ],
          ),
        ],
      ),
    );
  }
}

/// Steps on each of the last 7 days, oldest first and always left to right, like the app's other charts.
class _StepsWeek extends StatelessWidget {
  const _StepsWeek({required this.days});

  final List<HealthDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final today = DateKey.of(DateTime.now());
    final steps = {for (final d in days) d.date: d.steps};
    final week = [for (var ago = 6; ago >= 0; ago--) DateKey.add(today, -ago)];
    final top = week.map((d) => steps[d] ?? 0).reduce(math.max);
    if (top == 0) return const SizedBox.shrink();
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.healthStepsWeek, style: text.titleMedium),
          const SizedBox(height: AppSpace.s16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final date in week)
                  Expanded(
                    child: Semantics(
                      label:
                          '${AppDates.day(context, DateKey.parse(date))}: '
                          '${steps[date] == null ? l10n.healthNone : '${formatAmount(steps[date]!)} ${l10n.healthSteps}'}',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          Container(
                            height: math.max(3, 96 * (steps[date] ?? 0) / top),
                            margin: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s4),
                            decoration: BoxDecoration(
                              color: steps[date] == null ? r.border : (date == today ? r.primaryInk : r.barSel),
                              borderRadius: BorderRadius.circular(AppRadius.xs),
                            ),
                          ),
                          const SizedBox(height: AppSpace.s4),
                          Text(
                            AppDates.weekdayNarrow(context, DateKey.parse(date)),
                            style: text.labelSmall?.copyWith(color: r.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The common kinds by name; the rest are "Workout".
String _workoutName(AppLocalizations l10n, String type) => switch (type) {
  'RUNNING' || 'RUNNING_TREADMILL' => l10n.healthRun,
  'WALKING' || 'WALKING_TREADMILL' || 'HIKING' => l10n.healthWalk,
  'BIKING' || 'BIKING_STATIONARY' => l10n.healthRide,
  'SWIMMING' || 'SWIMMING_POOL' || 'SWIMMING_OPEN_WATER' => l10n.healthSwim,
  'STRENGTH_TRAINING' ||
  'TRADITIONAL_STRENGTH_TRAINING' ||
  'FUNCTIONAL_STRENGTH_TRAINING' ||
  'WEIGHTLIFTING' => l10n.healthStrength,
  'HIGH_INTENSITY_INTERVAL_TRAINING' => 'HIIT',
  'YOGA' => l10n.healthYoga,
  _ => l10n.healthWorkout,
};
