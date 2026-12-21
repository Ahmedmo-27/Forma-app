import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/coach_note_card.dart';
import '../coaching/coaching_screen.dart';
import '../coaching/workout_card.dart';
import 'exercise_picker_screen.dart';
import 'record_dialog.dart';
import 'training_screen.dart';

/// The server's limits.
const _maxSets = 30;
const _maxExercises = 30;

/// One set as the member types it. [a] and [b] follow the exercise: reps and kg, seconds, or km and minutes.
class _SetDraft {
  _SetDraft(this.type, [TrainingSet s = const TrainingSet()]) {
    String show(num? v) => v == null || v == 0 ? '' : fmtNum(v, places: 2);
    switch (type) {
      case TrackingType.time:
        a.text = show(s.durationSec);
      case TrackingType.distanceTime:
        a.text = show(s.distanceM == null ? null : s.distanceM! / 1000);
        b.text = show(s.durationSec == null ? null : s.durationSec! / 60);
      case TrackingType.reps:
      case TrackingType.repsWeight:
        a.text = show(s.reps);
        b.text = show(s.weightKg);
    }
  }

  final TrackingType type;
  final a = TextEditingController();
  final b = TextEditingController();

  static double? _num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  TrainingSet get value {
    final (x, y) = (_num(a), _num(b));
    return switch (type) {
      TrackingType.time => TrainingSet(durationSec: x?.round()),
      TrackingType.distanceTime => TrainingSet(
        distanceM: x == null ? null : (x * 1000).roundToDouble(),
        durationSec: y == null ? null : (y * 60).round(),
      ),
      TrackingType.reps => TrainingSet(reps: x?.round()),
      TrackingType.repsWeight => TrainingSet(reps: x?.round(), weightKg: y),
    };
  }

  void dispose() {
    a.dispose();
    b.dispose();
  }
}

class _ExerciseDraft {
  _ExerciseDraft(this.exercise, List<TrainingSet> sets)
    : sets = [for (final s in sets.isEmpty ? const [TrainingSet()] : sets) _SetDraft(exercise.trackingType, s)];

  final LibraryExercise exercise;
  final List<_SetDraft> sets;

  void dispose() {
    for (final s in sets) {
      s.dispose();
    }
  }
}

/// Log a workout, or change one from the last 30 days.
class LogWorkoutScreen extends StatefulWidget {
  const LogWorkoutScreen({super.key, required this.api, required this.overview, this.workout, this.draft});

  final CoachingApi api;
  final TrainingOverview overview;

  /// The workout being changed; a new one when null.
  final OwnWorkout? workout;

  /// A new workout that was never saved, to go on with.
  final OwnWorkout? draft;

  @override
  State<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends State<LogWorkoutScreen> {
  static const _draftDelay = Duration(milliseconds: 500);

  /// What the screen opens with. A draft keeps its id, so a workout the server already got is not saved twice.
  late final _start = widget.workout ?? widget.draft;
  late final _id = _start?.id ?? _newId();
  late final _title = TextEditingController(text: _start?.title ?? '');
  late String _date = _start?.date ?? DateKey.of(DateTime.now());
  late final _exercises = [
    for (final e in _start?.exercises ?? const <LoggedExercise>[]) _ExerciseDraft(e.exercise, e.sets),
  ];
  late bool _changed = widget.draft != null;
  bool _showErrors = false;
  bool _busy = false;
  Timer? _draftTimer;
  late final AppLifecycleListener _lifecycle;

  /// Exercises and sets closing on screen: already removed as far as the member and Save know.
  final _leaving = <Object>{};

  static String _newId() {
    final random = Random.secure();
    return List.generate(32, (_) => random.nextInt(16).toRadixString(16)).join();
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _saveWaitingDraft);
  }

  /// Keeps what is typed on the phone. Only for a new workout: a saved one is still there if a change is lost.
  void _saveDraft() {
    final draft = _current;
    final empty = draft.exercises.isEmpty && draft.title.isEmpty;
    widget.api.store.writeDraft(empty ? null : draft).ignore();
  }

  void _saveWaitingDraft() {
    if (!(_draftTimer?.isActive ?? false)) return;
    _draftTimer!.cancel();
    _saveDraft();
  }

  Future<void> _clearDraft() async {
    _draftTimer?.cancel();
    if (widget.workout == null) await widget.api.store.writeDraft(null);
  }

  /// The workout as typed, without rows closing on screen.
  OwnWorkout get _current {
    bool kept(Object row) => !_leaving.contains(row);
    return OwnWorkout(
      id: _id,
      date: _date,
      title: _title.text.trim(),
      notes: widget.workout?.notes ?? '',
      feedback: widget.workout?.feedback,
      exercises: [
        for (final e in _exercises.where(kept))
          LoggedExercise(exercise: e.exercise, sets: [for (final s in e.sets.where(kept)) s.value]),
      ],
    );
  }

  @override
  void dispose() {
    _saveWaitingDraft(); // A tapped notification closes this screen without asking.
    _lifecycle.dispose();
    _title.dispose();
    for (final e in _exercises) {
      e.dispose();
    }
    super.dispose();
  }

  void _edit(VoidCallback change) {
    setState(() {
      change();
      _changed = true;
    });
    if (widget.workout != null) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(_draftDelay, _saveDraft);
  }

  Future<void> _remove(Object row, Future<void> Function() close) async {
    if (!_leaving.add(row)) return;
    _edit(() {});
    await close();
    if (mounted) _drop(row);
  }

  void _drop(Object row) {
    if (!_leaving.remove(row)) return;
    _edit(() {
      _exercises.remove(row);
      for (final e in _exercises) {
        e.sets.remove(row);
      }
    });
    // Its text fields are still on screen until this frame ends.
    WidgetsBinding.instance.addPostFrameCallback((_) => row is _SetDraft ? row.dispose() : (row as _ExerciseDraft).dispose());
  }

  /// The sets of the last time they did this exercise, so most numbers are already right.
  List<TrainingSet> _lastSets(String exerciseId) {
    for (final w in widget.overview.workouts) {
      for (final e in w.exercises) {
        if (e.exercise.id == exerciseId) return e.sets;
      }
    }
    return const [];
  }

  Future<void> _addExercise() async {
    final seen = <String>{};
    final recent = [
      for (final w in widget.overview.workouts)
        for (final e in w.exercises)
          if (seen.add(e.exercise.id)) e.exercise,
    ];
    final picked = await Navigator.of(
      context,
    ).push<LibraryExercise>(MaterialPageRoute(builder: (_) => ExercisePickerScreen(api: widget.api, recent: recent)));
    if (picked != null && mounted) _edit(() => _exercises.add(_ExerciseDraft(picked, _lastSets(picked.id))));
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day - ownWorkoutPastDays);
    final current = DateKey.parse(_date);
    final picked = await showDatePicker(
      context: context,
      firstDate: current.isBefore(first) ? current : first,
      lastDate: current.isAfter(today) ? current : today,
      initialDate: current,
    );
    if (picked != null && mounted) _edit(() => _date = DateKey.of(picked));
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    _leaving.toList().forEach(_drop);
    final complete = _exercises.every((e) => e.sets.every((s) => s.value.isFilled(e.exercise.trackingType)));
    if (_exercises.isEmpty || !complete) {
      setState(() => _showErrors = true);
      showActionSnack(context, _exercises.isEmpty ? l10n.trainingAddOneExercise : l10n.trainingFillSets, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final saved = _current;
      final outcome = await widget.api.saveOwnWorkout(saved);
      if (outcome != SaveOutcome.rejected) await _clearDraft();
      if (!mounted) return;
      if (outcome == SaveOutcome.rejected) {
        // Keep what they typed on the screen.
        setState(() => _busy = false);
        showActionSnack(context, l10n.trainingNotSaved, error: true);
        return;
      }
      final isNew = widget.workout == null;
      showActionSnack(
        context,
        outcome == SaveOutcome.queued ? l10n.coachingSavedOffline : (isNew ? l10n.workoutLoggedCheer : l10n.trainingSaved),
      );
      final records = isNew ? widget.overview.recordsIn(saved) : const <NewRecord>[];
      final navigator = Navigator.of(context)..pop();
      if (records.isEmpty) return;
      AppHaptics.success();
      showDialog<void>(context: navigator.context, builder: (_) => RecordDialog(records: records)).ignore();
      showConfetti(context); // After the card, so it falls in front of it.
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await confirmAction(context, title: l10n.trainingDeleteTitle, confirmLabel: l10n.coachingDelete);
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.api.deleteOwnWorkout(_id);
      if (!mounted) return;
      showActionSnack(context, l10n.trainingDeleted);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final ok = await confirmAction(
      context,
      title: l10n.trainingLeaveTitle,
      body: l10n.trainingLeaveBody,
      confirmLabel: l10n.trainingLeave,
    );
    if (!ok) return;
    await _clearDraft();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = widget.overview.workouts.firstOrNull;
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.workout == null ? l10n.trainingLogWorkout : l10n.trainingEditWorkout),
          actions: [
            if (widget.workout != null)
              IconButton(tooltip: l10n.coachingDelete, onPressed: _busy ? null : _delete, icon: const Icon(Icons.delete_outline)),
          ],
        ),
        body: PageWidth(child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s32),
          children: [
            // Said before every save, so nobody is surprised later by what a coach can read.
            AppAlert(
              tone: Tone.neutral,
              icon: widget.overview.hasPt ? Icons.visibility_outlined : Icons.lock_outline,
              message: widget.overview.hasPt ? l10n.trainingPrivacyPt : l10n.trainingPrivacy,
            ),
            const SizedBox(height: AppSpace.s12),
            if (widget.workout?.feedback case final note?) ...[
              CoachNoteCard(note: note),
              const SizedBox(height: AppSpace.s12),
            ],
            TextField(
              controller: _title,
              maxLength: 80,
              decoration: InputDecoration(labelText: l10n.trainingName, hintText: l10n.trainingNameHint, counterText: ''),
              onChanged: (_) => _edit(() {}),
            ),
            const SizedBox(height: AppSpace.s12),
            ListGroup(
              children: [
                ListRow(
                  icon: Icons.calendar_today_outlined,
                  title: AppDates.day(context, DateKey.parse(_date)),
                  subtitle: l10n.coachingMeasuredOn,
                  onTap: _pickDate,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s12),
            for (final e in _exercises)
              ClosingRow(
                key: ObjectKey(e),
                builder: (context, close) => Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
                  child: _ExerciseCard(
                    draft: e,
                    showErrors: _showErrors,
                    onEdit: _edit,
                    leaving: _leaving,
                    onRemove: () => _remove(e, close),
                    onRemoveSet: _remove,
                  ),
                ),
              ),
            if (_exercises.isEmpty && widget.workout == null && last != null) ...[
              OutlinedButton.icon(
                onPressed: () => _edit(() => _exercises.addAll([for (final e in last.exercises) _ExerciseDraft(e.exercise, e.sets)])),
                icon: const Icon(Icons.replay),
                label: Text(l10n.trainingCopyLast),
              ),
              const SizedBox(height: AppSpace.s8),
            ],
            if (_exercises.length < _maxExercises)
              OutlinedButton.icon(onPressed: _addExercise, icon: const Icon(Icons.add), label: Text(l10n.trainingAddExercise)),
          ],
        )),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsetsDirectional.all(AppSpace.gutter).resolve(Directionality.of(context)),
          child: PressScale(
            builder: (_, states) => FilledButton(
              statesController: states,
              onPressed: _busy ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
              child: BusySwap(busy: _busy, child: Text(l10n.coachingSave)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.draft,
    required this.onEdit,
    required this.leaving,
    required this.onRemove,
    required this.onRemoveSet,
    required this.showErrors,
  });

  final _ExerciseDraft draft;
  final void Function(VoidCallback change) onEdit;
  final Set<Object> leaving;
  final VoidCallback onRemove;
  final void Function(Object set, Future<void> Function() close) onRemoveSet;
  final bool showErrors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final type = draft.exercise.trackingType;
    final (labelA, labelB) = switch (type) {
      TrackingType.time => (l10n.trainingSecondsLabel, null),
      TrackingType.distanceTime => (l10n.trainingKmLabel, l10n.trainingMinutesLabel),
      TrackingType.reps => (l10n.coachingReps, null),
      TrackingType.repsWeight => (l10n.coachingReps, l10n.coachingKg),
    };
    final kept = draft.sets.where((s) => !leaving.contains(s)).toList();
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExerciseThumb(url: draft.exercise.thumbnailUrl, size: AppSpace.s48),
              const SizedBox(width: AppSpace.s12),
              Expanded(
                child: Text(
                  draft.exercise.name.of(l10n.localeName),
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: l10n.trainingRemoveExercise,
                onPressed: onRemove,
                icon: Icon(Icons.close, color: r.muted),
              ),
            ],
          ),
          for (final (i, s) in draft.sets.indexed)
            ClosingRow(
              key: ObjectKey(s),
              builder: (context, close) => Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpace.s12),
                child: Row(
                  children: [
                    SizedBox(
                      width: AppSpace.s32,
                      child: Text(
                        '${i + 1}',
                        semanticsLabel: l10n.coachingSetLabel(i + 1),
                        style: text.bodyMedium?.copyWith(color: r.muted),
                      ),
                    ),
                    for (final (controller, label) in [(s.a, labelA), if (labelB != null) (s.b, labelB)]) ...[
                      Expanded(
                        child: TextField(
                          controller: controller,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: InputDecoration(
                            labelText: label,
                            isDense: true,
                            errorText: showErrors && controller == s.a && !s.value.isFilled(type) ? l10n.trainingFillIn : null,
                          ),
                          onChanged: (_) => onEdit(() {}),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s8),
                    ],
                    IconButton(
                      tooltip: l10n.trainingRemoveSet(i + 1),
                      onPressed: kept.length == 1 ? null : () => onRemoveSet(s, close),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
          if (draft.sets.length < _maxSets)
            TextButton.icon(
              onPressed: () => onEdit(() => draft.sets.add(_SetDraft(type, kept.last.value))),
              icon: const Icon(Icons.add),
              label: Text(l10n.trainingAddSet),
            ),
        ],
      ),
    );
  }
}
