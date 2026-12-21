/// Coaching plans in the member app (docs/COACHING_PLANS_PLAN.md C5–C6): today's workout and meals with the
/// member's ticks, the plan overview, adherence history and InBody measurements.
///
/// Parsed from /member-portal/coaching/*. Every parser is lenient: a missing field gets a safe default so an
/// older or newer server never crashes the screen.
library;

int? _int(dynamic v) => v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));
double? _num(dynamic v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const {};
List<Map<String, dynamic>> _list(dynamic v) => (v is List ? v : const []).whereType<Map<String, dynamic>>().toList();
List<int> _ints(dynamic v) => (v is List ? v : const []).map(_int).whereType<int>().toList();
DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();

/// Why there is no plan to show.
enum PlanEmptyReason {
  /// The coach has not published one.
  none,

  /// The coach hid it, or it is outside its dates.
  hidden,

  /// Hidden when the PT period ended.
  ptExpired;

  static PlanEmptyReason parse(dynamic v) => switch (v) {
    'pt_expired' => PlanEmptyReason.ptExpired,
    'hidden' => PlanEmptyReason.hidden,
    _ => PlanEmptyReason.none,
  };
}

/// An English and Arabic name; [of] picks the app language, falling back to the other one.
class LocalName {
  const LocalName({this.en, this.ar});

  final String? en;
  final String? ar;

  factory LocalName.fromJson(dynamic json) {
    final m = _map(json);
    return LocalName(en: _str(m['en']), ar: _str(m['ar']));
  }

  String of(String languageCode) => (languageCode == 'ar' ? (ar ?? en) : (en ?? ar)) ?? '';
}

class PlanHeader {
  const PlanHeader({required this.id, required this.title, this.notes = '', required this.version, this.goal = 'general', this.endDate});

  final String id;
  final String title;
  final String notes;
  final int version;
  final String goal;
  final DateTime? endDate;

  factory PlanHeader.fromJson(Map<String, dynamic> json) => PlanHeader(
    id: '${json['id'] ?? ''}',
    title: _str(json['title']) ?? '',
    notes: _str(json['notes']) ?? '',
    version: _int(json['version']) ?? 0,
    goal: _str(json['goal']) ?? 'general',
    endDate: _date(json['endDate']),
  );
}

// ---------------------------------------------------------------------------------------------------------------
// Workout

class PlanSet {
  const PlanSet({this.type = 'working', this.reps, this.repsMax, this.durationSec, this.targetWeightKg, this.targetRpe});

  final String type;
  final int? reps;
  final int? repsMax;
  final int? durationSec;
  final double? targetWeightKg;
  final double? targetRpe;

  bool get isWarmup => type == 'warmup';

  factory PlanSet.fromJson(Map<String, dynamic> json) => PlanSet(
    type: _str(json['type']) ?? 'working',
    reps: _int(json['reps']),
    repsMax: _int(json['repsMax']),
    durationSec: _int(json['durationSec']),
    targetWeightKg: _num(json['targetWeightKg']),
    targetRpe: _num(json['targetRpe']),
  );

  /// "8–12", "10", or null when the set is timed.
  String? get repsLabel {
    if (reps == null) return null;
    return repsMax != null && repsMax! > reps! ? '$reps–$repsMax' : '$reps';
  }
}

class PlanExercise {
  const PlanExercise({
    this.exerciseKind,
    this.exerciseId,
    required this.name,
    this.primaryMuscle,
    this.thumbnailUrl,
    this.equipmentLabel,
    this.supersetGroup,
    this.restSec,
    this.tempo,
    this.notes = '',
    this.sets = const [],
  });

  /// "reference" or "custom" plus its id: opens the technique sheet. Null from an older server.
  final String? exerciseKind;
  final String? exerciseId;
  final LocalName name;
  final String? primaryMuscle;
  final String? thumbnailUrl;
  final String? equipmentLabel;
  final String? supersetGroup;
  final int? restSec;
  final String? tempo;
  final String notes;
  final List<PlanSet> sets;

  bool get hasDetail => exerciseKind != null && exerciseId != null;

  factory PlanExercise.fromJson(Map<String, dynamic> json) => PlanExercise(
    exerciseKind: _str(json['exerciseKind']),
    exerciseId: _str(json['exerciseId']),
    name: LocalName.fromJson(json['name']),
    primaryMuscle: _str(json['primaryMuscle']),
    thumbnailUrl: _str(json['thumbnailUrl']),
    equipmentLabel: _str(json['equipmentLabel']),
    supersetGroup: _str(json['supersetGroup']),
    restSec: _int(json['restSec']),
    tempo: _str(json['tempo']),
    notes: _str(json['notes']) ?? '',
    sets: _list(json['sets']).map(PlanSet.fromJson).toList(),
  );
}

/// English and Arabic lists of lines (technique steps, cues); [of] picks the app language, falling back.
class LocalLines {
  const LocalLines({this.en = const [], this.ar = const []});

  final List<String> en;
  final List<String> ar;

  static List<String> _lines(dynamic v) => (v is List ? v : const []).map(_str).whereType<String>().toList();

  factory LocalLines.fromJson(dynamic json) {
    final m = _map(json);
    return LocalLines(en: _lines(m['en']), ar: _lines(m['ar']));
  }

  List<String> of(String languageCode) => languageCode == 'ar' ? (ar.isNotEmpty ? ar : en) : (en.isNotEmpty ? en : ar);
}

/// How to do one exercise of the plan: photos, the machine, steps and cues
/// (GET /member-portal/coaching/exercises/:kind/:id).
class ExerciseDetail {
  const ExerciseDetail({
    required this.name,
    this.primaryMuscle,
    this.secondaryMuscles = const [],
    this.imageUrls = const [],
    this.mediaUrl,
    this.instructions = const LocalLines(),
    this.cues = const LocalLines(),
    this.machineName,
    this.machineImageUrl,
    this.gymMachineLabel,
  });

  final LocalName name;
  final String? primaryMuscle;
  final List<String> secondaryMuscles;
  final List<String> imageUrls;
  final String? mediaUrl;
  final LocalLines instructions;
  final LocalLines cues;
  final LocalName? machineName;
  final String? machineImageUrl;
  final String? gymMachineLabel;

  factory ExerciseDetail.fromJson(Map<String, dynamic> json) {
    final e = _map(json['exercise']);
    final machine = e['machine'] is Map<String, dynamic> ? e['machine'] as Map<String, dynamic> : null;
    return ExerciseDetail(
      name: LocalName.fromJson(e['name']),
      primaryMuscle: _str(e['primaryMuscle']),
      secondaryMuscles: (e['secondaryMuscles'] is List ? e['secondaryMuscles'] as List : const []).map(_str).whereType<String>().toList(),
      imageUrls: _list(e['images']).map((i) => _str(i['url'])).whereType<String>().toList(),
      mediaUrl: _str(e['mediaUrl']),
      instructions: LocalLines.fromJson(e['instructions']),
      cues: LocalLines.fromJson(e['cues']),
      machineName: machine == null ? null : LocalName.fromJson(machine['name']),
      machineImageUrl: machine == null ? null : _str(machine['imageUrl']),
      gymMachineLabel: _str(e['gymMachineLabel']),
    );
  }
}

class WorkoutDay {
  const WorkoutDay({required this.key, required this.name, this.weekdays = const [], this.notes = '', this.exercises = const []});

  final String key;
  final String name;

  /// 0 = Sunday … 6 = Saturday.
  final List<int> weekdays;
  final String notes;
  final List<PlanExercise> exercises;

  factory WorkoutDay.fromJson(Map<String, dynamic> json) => WorkoutDay(
    key: '${json['key'] ?? ''}',
    name: _str(json['name']) ?? '',
    weekdays: _ints(json['weekdays']),
    notes: _str(json['notes']) ?? '',
    exercises: _list(json['exercises']).map(PlanExercise.fromJson).toList(),
  );

  int get setCount => exercises.fold(0, (n, e) => n + e.sets.length);
}

/// A day in the plan's list, for picking one on a rest day.
class WorkoutDaySummary {
  const WorkoutDaySummary({required this.key, required this.name, this.weekdays = const [], this.exerciseCount = 0, this.setCount = 0});

  final String key;
  final String name;
  final List<int> weekdays;
  final int exerciseCount;
  final int setCount;

  factory WorkoutDaySummary.fromJson(Map<String, dynamic> json) => WorkoutDaySummary(
    key: '${json['key'] ?? ''}',
    name: _str(json['name']) ?? '',
    weekdays: _ints(json['weekdays']),
    exerciseCount: _int(json['exerciseCount']) ?? 0,
    setCount: _int(json['setCount']) ?? 0,
  );
}

/// One ticked set.
class SetEntry {
  SetEntry({required this.exerciseIdx, required this.setIdx, this.done = false, this.actualReps, this.actualWeightKg});

  final int exerciseIdx;
  final int setIdx;
  bool done;
  int? actualReps;
  double? actualWeightKg;

  factory SetEntry.fromJson(Map<String, dynamic> json) => SetEntry(
    exerciseIdx: _int(json['exerciseIdx']) ?? 0,
    setIdx: _int(json['setIdx']) ?? 0,
    done: json['done'] == true,
    actualReps: _int(json['actualReps']),
    actualWeightKg: _num(json['actualWeightKg']),
  );

  Map<String, dynamic> toJson() => {
    'exerciseIdx': exerciseIdx,
    'setIdx': setIdx,
    'done': done,
    'actualReps': actualReps,
    'actualWeightKg': actualWeightKg,
  };
}

/// The member's ticks for one workout day, keyed by exercise and set.
class WorkoutTicks {
  WorkoutTicks([Iterable<SetEntry> entries = const []]) {
    for (final e in entries) {
      _byKey['${e.exerciseIdx}:${e.setIdx}'] = e;
    }
  }

  final Map<String, SetEntry> _byKey = {};

  factory WorkoutTicks.fromJson(dynamic json) => WorkoutTicks(_list(json).map(SetEntry.fromJson));

  SetEntry entry(int exerciseIdx, int setIdx) =>
      _byKey.putIfAbsent('$exerciseIdx:$setIdx', () => SetEntry(exerciseIdx: exerciseIdx, setIdx: setIdx));

  SetEntry? peek(int exerciseIdx, int setIdx) => _byKey['$exerciseIdx:$setIdx'];

  bool isDone(int exerciseIdx, int setIdx) => _byKey['$exerciseIdx:$setIdx']?.done ?? false;

  int doneCount(WorkoutDay day) {
    var n = 0;
    for (var e = 0; e < day.exercises.length; e++) {
      for (var s = 0; s < day.exercises[e].sets.length; s++) {
        if (isDone(e, s)) n++;
      }
    }
    return n;
  }

  /// Entries worth sending: ticked sets and sets with an actual value typed in.
  List<SetEntry> get entries {
    final list = _byKey.values.where((e) => e.done || e.actualReps != null || e.actualWeightKg != null).toList()
      ..sort((a, b) => a.exerciseIdx != b.exerciseIdx ? a.exerciseIdx - b.exerciseIdx : a.setIdx - b.setIdx);
    return list;
  }

  List<Map<String, dynamic>> toJson() => [for (final e in entries) e.toJson()];
}

class WorkoutToday {
  const WorkoutToday({
    required this.available,
    this.reason = PlanEmptyReason.none,
    this.plan,
    this.restDay = false,
    this.day,
    this.days = const [],
    this.completedAt,
    required this.ticks,
  });

  final bool available;
  final PlanEmptyReason reason;
  final PlanHeader? plan;
  final bool restDay;
  final WorkoutDay? day;
  final List<WorkoutDaySummary> days;
  final DateTime? completedAt;
  final WorkoutTicks ticks;

  factory WorkoutToday.fromJson(Map<String, dynamic> json) {
    final log = _map(json['log']);
    return WorkoutToday(
      available: json['available'] == true,
      reason: PlanEmptyReason.parse(json['reason']),
      plan: json['plan'] is Map<String, dynamic> ? PlanHeader.fromJson(json['plan']) : null,
      restDay: json['restDay'] == true,
      day: json['day'] is Map<String, dynamic> ? WorkoutDay.fromJson(json['day']) : null,
      days: _list(json['days']).map(WorkoutDaySummary.fromJson).toList(),
      completedAt: _date(log['completedAt']),
      ticks: WorkoutTicks.fromJson(log['entries']),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Nutrition

/// kcal and macros in grams.
class Nutrients {
  const Nutrients({this.kcal = 0, this.proteinG = 0, this.carbsG = 0, this.fatG = 0, this.fiberG = 0});

  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  static const zero = Nutrients();

  factory Nutrients.fromJson(dynamic json) {
    final m = _map(json);
    return Nutrients(
      kcal: _num(m['kcal']) ?? 0,
      proteinG: _num(m['proteinG']) ?? 0,
      carbsG: _num(m['carbsG']) ?? 0,
      fatG: _num(m['fatG']) ?? 0,
      fiberG: _num(m['fiberG']) ?? 0,
    );
  }

  Nutrients operator +(Nutrients o) => Nutrients(
    kcal: kcal + o.kcal,
    proteinG: proteinG + o.proteinG,
    carbsG: carbsG + o.carbsG,
    fatG: fatG + o.fatG,
    fiberG: fiberG + o.fiberG,
  );
}

/// The coach's daily targets; a null field has no target.
class NutritionTargets {
  const NutritionTargets({this.kcal, this.proteinG, this.carbsG, this.fatG, this.fiberG, this.waterL});

  final double? kcal;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final double? fiberG;
  final double? waterL;

  factory NutritionTargets.fromJson(dynamic json) {
    final m = _map(json);
    return NutritionTargets(
      kcal: _num(m['kcal']),
      proteinG: _num(m['proteinG']),
      carbsG: _num(m['carbsG']),
      fatG: _num(m['fatG']),
      fiberG: _num(m['fiberG']),
      waterL: _num(m['waterL']),
    );
  }
}

class MealItem {
  const MealItem({
    required this.name,
    required this.quantity,
    this.unitLabel = 'g',
    this.grams = 0,
    this.nutrients = Nutrients.zero,
    this.alternatives = const [],
  });

  final LocalName name;
  final double quantity;
  final String unitLabel;
  final double grams;
  final Nutrients nutrients;
  final List<MealItem> alternatives;

  factory MealItem.fromJson(Map<String, dynamic> json) => MealItem(
    name: LocalName.fromJson(json['name']),
    quantity: _num(json['quantity']) ?? 0,
    unitLabel: _str(json['unitLabel']) ?? 'g',
    grams: _num(json['grams']) ?? 0,
    nutrients: Nutrients.fromJson(json),
    alternatives: _list(json['alternatives']).map(MealItem.fromJson).toList(),
  );
}

class Meal {
  const Meal({required this.name, this.time, this.notes = '', this.items = const [], this.totals = Nutrients.zero});

  final String name;

  /// "08:00", or null.
  final String? time;
  final String notes;
  final List<MealItem> items;
  final Nutrients totals;

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    name: _str(json['name']) ?? '',
    time: _str(json['time']),
    notes: _str(json['notes']) ?? '',
    items: _list(json['items']).map(MealItem.fromJson).toList(),
    totals: Nutrients.fromJson(json['totals']),
  );
}

class DayType {
  const DayType({
    required this.key,
    required this.name,
    this.weekdays = const [],
    this.targets = const NutritionTargets(),
    this.meals = const [],
    this.totals = Nutrients.zero,
  });

  final String key;
  final String name;
  final List<int> weekdays;
  final NutritionTargets targets;
  final List<Meal> meals;
  final Nutrients totals;

  factory DayType.fromJson(Map<String, dynamic> json) => DayType(
    key: '${json['key'] ?? ''}',
    name: _str(json['name']) ?? '',
    weekdays: _ints(json['weekdays']),
    targets: NutritionTargets.fromJson(json['targets']),
    meals: _list(json['meals']).map(Meal.fromJson).toList(),
    totals: Nutrients.fromJson(json['totals']),
  );
}

/// What the member ticked for one meal: the whole meal, or some of its items.
class MealTick {
  MealTick({required this.mealIdx, this.done = false, Set<int>? itemsDone}) : itemsDone = itemsDone ?? <int>{};

  final int mealIdx;
  bool done;
  final Set<int> itemsDone;

  factory MealTick.fromJson(Map<String, dynamic> json) =>
      MealTick(mealIdx: _int(json['mealIdx']) ?? 0, done: json['done'] == true, itemsDone: _ints(json['itemsDone']).toSet());

  Map<String, dynamic> toJson() => {'mealIdx': mealIdx, 'done': done, 'itemsDone': (itemsDone.toList()..sort())};
}

class MealTicks {
  MealTicks([Iterable<MealTick> ticks = const []]) {
    for (final t in ticks) {
      _byMeal[t.mealIdx] = t;
    }
  }

  final Map<int, MealTick> _byMeal = {};

  factory MealTicks.fromJson(dynamic json) => MealTicks(_list(json).map(MealTick.fromJson));

  MealTick meal(int idx) => _byMeal.putIfAbsent(idx, () => MealTick(mealIdx: idx));

  bool mealDone(int idx) => _byMeal[idx]?.done ?? false;

  /// An item counts as eaten when it is ticked or its whole meal is.
  bool itemDone(int mealIdx, int itemIdx) => mealDone(mealIdx) || (_byMeal[mealIdx]?.itemsDone.contains(itemIdx) ?? false);

  int mealsDone(DayType day) => [for (var i = 0; i < day.meals.length; i++) mealDone(i)].where((d) => d).length;

  /// Nutrients eaten so far: whole ticked meals plus single ticked items.
  Nutrients eaten(DayType day) {
    var total = Nutrients.zero;
    for (var m = 0; m < day.meals.length; m++) {
      final meal = day.meals[m];
      for (var i = 0; i < meal.items.length; i++) {
        if (itemDone(m, i)) total = total + meal.items[i].nutrients;
      }
    }
    return total;
  }

  List<Map<String, dynamic>> toJson() {
    final list = _byMeal.values.where((t) => t.done || t.itemsDone.isNotEmpty).toList()..sort((a, b) => a.mealIdx - b.mealIdx);
    return [for (final t in list) t.toJson()];
  }
}

class NutritionToday {
  const NutritionToday({
    required this.available,
    this.reason = PlanEmptyReason.none,
    this.plan,
    this.tolerancePct = 5,
    this.dayType,
    required this.ticks,
  });

  final bool available;
  final PlanEmptyReason reason;
  final PlanHeader? plan;
  final double tolerancePct;
  final DayType? dayType;
  final MealTicks ticks;

  factory NutritionToday.fromJson(Map<String, dynamic> json) {
    final plan = _map(json['plan']);
    return NutritionToday(
      available: json['available'] == true,
      reason: PlanEmptyReason.parse(json['reason']),
      plan: plan.isEmpty ? null : PlanHeader.fromJson(plan),
      tolerancePct: _num(plan['tolerancePct']) ?? 5,
      dayType: json['dayType'] is Map<String, dynamic> ? DayType.fromJson(json['dayType']) : null,
      ticks: MealTicks.fromJson(_map(json['log'])['meals']),
    );
  }
}

/// GET /coaching/today.
class CoachingToday {
  const CoachingToday({required this.date, required this.today, required this.workout, required this.nutrition});

  /// The day shown, "YYYY-MM-DD" in the gym's time zone.
  final String date;

  /// The gym's today, "YYYY-MM-DD".
  final String today;
  final WorkoutToday workout;
  final NutritionToday nutrition;

  factory CoachingToday.fromJson(Map<String, dynamic> json) => CoachingToday(
    date: _str(json['date']) ?? '',
    today: _str(json['today']) ?? _str(json['date']) ?? '',
    workout: WorkoutToday.fromJson(_map(json['workout'])),
    nutrition: NutritionToday.fromJson(_map(json['nutrition'])),
  );

  bool get hasAnyPlan => workout.available || nutrition.available;
}

/// GET /coaching/plans: the whole week and every day type.
class CoachingPlans {
  const CoachingPlans({
    this.workoutPlan,
    this.workoutDays = const [],
    this.workoutReason = PlanEmptyReason.none,
    this.nutritionPlan,
    this.dayTypes = const [],
    this.nutritionReason = PlanEmptyReason.none,
  });

  final PlanHeader? workoutPlan;
  final List<WorkoutDay> workoutDays;
  final PlanEmptyReason workoutReason;
  final PlanHeader? nutritionPlan;
  final List<DayType> dayTypes;
  final PlanEmptyReason nutritionReason;

  factory CoachingPlans.fromJson(Map<String, dynamic> json) {
    final w = _map(json['workout']);
    final n = _map(json['nutrition']);
    return CoachingPlans(
      workoutPlan: w['available'] == true && w['plan'] is Map<String, dynamic> ? PlanHeader.fromJson(w['plan']) : null,
      workoutDays: _list(w['days']).map(WorkoutDay.fromJson).toList(),
      workoutReason: PlanEmptyReason.parse(w['reason']),
      nutritionPlan: n['available'] == true && n['plan'] is Map<String, dynamic> ? PlanHeader.fromJson(n['plan']) : null,
      dayTypes: _list(n['dayTypes']).map(DayType.fromJson).toList(),
      nutritionReason: PlanEmptyReason.parse(n['reason']),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// History

class HistoryDay {
  const HistoryDay({
    required this.date,
    this.setsDone = 0,
    this.setsTotal = 0,
    this.workoutCompleted = false,
    this.mealsDone = 0,
    this.mealsTotal = 0,
  });

  final String date;
  final int setsDone;
  final int setsTotal;
  final bool workoutCompleted;
  final int mealsDone;
  final int mealsTotal;

  factory HistoryDay.fromJson(Map<String, dynamic> json) {
    final w = _map(json['workout']);
    final n = _map(json['nutrition']);
    return HistoryDay(
      date: _str(json['date']) ?? '',
      setsDone: _int(w['setsDone']) ?? 0,
      setsTotal: _int(w['setsTotal']) ?? 0,
      workoutCompleted: w['completed'] == true,
      mealsDone: _int(n['mealsDone']) ?? 0,
      mealsTotal: _int(n['mealsTotal']) ?? 0,
    );
  }

  bool get active => setsDone > 0 || mealsDone > 0;

  /// 0..1 across sets and meals, for the calendar's dot strength.
  double get score {
    final total = setsTotal + mealsTotal;
    return total == 0 ? 0 : ((setsDone + mealsDone) / total).clamp(0, 1).toDouble();
  }
}

class CoachingHistory {
  const CoachingHistory({required this.from, required this.to, required this.today, this.streak = 0, this.days = const []});

  final String from;
  final String to;
  final String today;
  final int streak;
  final List<HistoryDay> days;

  factory CoachingHistory.fromJson(Map<String, dynamic> json) => CoachingHistory(
    from: _str(json['from']) ?? '',
    to: _str(json['to']) ?? '',
    today: _str(json['today']) ?? _str(json['to']) ?? '',
    streak: _int(json['streak']) ?? 0,
    days: _list(json['days']).map(HistoryDay.fromJson).toList(),
  );

  HistoryDay? on(String date) {
    for (final d in days) {
      if (d.date == date) return d;
    }
    return null;
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Measurements

class Measurement {
  const Measurement({
    required this.id,
    required this.measuredAt,
    this.recordedByMember = false,
    this.weightKg,
    this.skeletalMuscleMassKg,
    this.bodyFatMassKg,
    this.bodyFatPct,
    this.bmi,
    this.visceralFatLevel,
    this.bmrKcal,
    this.totalBodyWaterL,
    this.inbodyScore,
    this.notes = '',
    this.coachComment = '',
    this.canDelete = false,
    this.deltaWeightKg,
    this.deltaBodyFatPct,
    this.deltaMuscleKg,
  });

  final String id;
  final DateTime measuredAt;
  final bool recordedByMember;
  final double? weightKg;
  final double? skeletalMuscleMassKg;
  final double? bodyFatMassKg;
  final double? bodyFatPct;
  final double? bmi;
  final double? visceralFatLevel;
  final double? bmrKcal;
  final double? totalBodyWaterL;
  final double? inbodyScore;
  final String notes;
  final String coachComment;
  final bool canDelete;

  /// Change from the previous entry.
  final double? deltaWeightKg;
  final double? deltaBodyFatPct;
  final double? deltaMuscleKg;

  factory Measurement.fromJson(Map<String, dynamic> json) {
    final d = _map(json['deltas']);
    return Measurement(
      id: '${json['id'] ?? ''}',
      measuredAt: _date(json['measuredAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      recordedByMember: json['recordedBy'] == 'member',
      weightKg: _num(json['weightKg']),
      skeletalMuscleMassKg: _num(json['skeletalMuscleMassKg']),
      bodyFatMassKg: _num(json['bodyFatMassKg']),
      bodyFatPct: _num(json['bodyFatPct']),
      bmi: _num(json['bmi']),
      visceralFatLevel: _num(json['visceralFatLevel']),
      bmrKcal: _num(json['bmrKcal']),
      totalBodyWaterL: _num(json['totalBodyWaterL']),
      inbodyScore: _num(json['inbodyScore']),
      notes: _str(json['notes']) ?? '',
      coachComment: _str(json['coachComment']) ?? '',
      canDelete: json['canDelete'] == true,
      deltaWeightKg: _num(d['weightKg']),
      deltaBodyFatPct: _num(d['bodyFatPct']),
      deltaMuscleKg: _num(d['skeletalMuscleMassKg']),
    );
  }
}

class MeasurementList {
  const MeasurementList({this.items = const [], this.sinceFirstWeightKg, this.sinceFirstBodyFatPct});

  /// Newest first.
  final List<Measurement> items;
  final double? sinceFirstWeightKg;
  final double? sinceFirstBodyFatPct;

  factory MeasurementList.fromJson(Map<String, dynamic> json) {
    final s = _map(json['sinceFirst']);
    return MeasurementList(
      items: _list(json['items']).map(Measurement.fromJson).toList(),
      sinceFirstWeightKg: _num(s['weightKg']),
      sinceFirstBodyFatPct: _num(s['bodyFatPct']),
    );
  }
}

/// What the member types in the add-measurement form (POST /coaching/measurements).
class NewMeasurement {
  const NewMeasurement({
    required this.weightKg,
    this.measuredAt,
    this.skeletalMuscleMassKg,
    this.bodyFatMassKg,
    this.bodyFatPct,
    this.bmi,
    this.visceralFatLevel,
    this.bmrKcal,
    this.totalBodyWaterL,
    this.proteinKg,
    this.mineralKg,
    this.inbodyScore,
    this.notes,
  });

  final double weightKg;
  final DateTime? measuredAt;
  final double? skeletalMuscleMassKg;
  final double? bodyFatMassKg;
  final double? bodyFatPct;
  final double? bmi;
  final double? visceralFatLevel;
  final double? bmrKcal;
  final double? totalBodyWaterL;
  final double? proteinKg;
  final double? mineralKg;
  final double? inbodyScore;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'weightKg': weightKg,
    if (measuredAt != null) 'measuredAt': measuredAt!.toUtc().toIso8601String(),
    if (skeletalMuscleMassKg != null) 'skeletalMuscleMassKg': skeletalMuscleMassKg,
    if (bodyFatMassKg != null) 'bodyFatMassKg': bodyFatMassKg,
    if (bodyFatPct != null) 'bodyFatPct': bodyFatPct,
    if (bmi != null) 'bmi': bmi,
    if (visceralFatLevel != null) 'visceralFatLevel': visceralFatLevel,
    if (bmrKcal != null) 'bmrKcal': bmrKcal,
    if (totalBodyWaterL != null) 'totalBodyWaterL': totalBodyWaterL,
    if (proteinKg != null) 'proteinKg': proteinKg,
    if (mineralKg != null) 'mineralKg': mineralKg,
    if (inbodyScore != null) 'inbodyScore': inbodyScore,
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
  };
}

/// "YYYY-MM-DD" ↔ a local calendar date (no time zone shift).
abstract final class DateKey {
  static DateTime parse(String key) {
    final p = key.split('-').map(int.tryParse).toList();
    if (p.length != 3 || p.contains(null)) return DateTime(1970);
    return DateTime(p[0]!, p[1]!, p[2]!);
  }

  static String of(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String add(String key, int days) {
    final d = parse(key);
    return of(DateTime(d.year, d.month, d.day + days));
  }
}

/// What the server read off an InBody printout (OCR on our own server). Only a draft: the member checks every number before saving.
class InbodyScan {
  const InbodyScan({required this.values, this.measuredOn, this.found = const [], this.dropped = const [], this.unsure = const []});

  /// Field name (as in [NewMeasurement.toJson]) -> value read, or null.
  final Map<String, double?> values;

  /// The test date printed on the report.
  final DateTime? measuredOn;

  /// Fields that were read.
  final List<String> found;

  /// Fields that were read but out of range, so left empty for the member to type.
  final List<String> dropped;

  /// Fields filled in but worth a careful look (the readings disagreed or a decimal point was put back).
  final List<String> unsure;

  factory InbodyScan.fromJson(Map<String, dynamic> json) {
    final raw = json['values'] is Map ? Map<String, dynamic>.from(json['values'] as Map) : const <String, dynamic>{};
    final date = json['measuredOn'];
    return InbodyScan(
      values: raw.map((k, v) => MapEntry(k, v is num ? v.toDouble() : null)),
      measuredOn: date is String ? DateTime.tryParse(date) : null,
      found: (json['found'] as List? ?? const []).whereType<String>().toList(),
      dropped: (json['dropped'] as List? ?? const []).whereType<String>().toList(),
      unsure: (json['unsure'] as List? ?? const []).whereType<String>().toList(),
    );
  }
}

/// The coach's note on one logged workout. One per workout, no replies.
class CoachNote {
  const CoachNote({required this.text, this.coachName = '', this.at});

  final String text;
  final String coachName;
  final DateTime? at;

  /// Null when there is no note (also for servers that never send one).
  static CoachNote? fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    final text = _str(json['text']);
    if (text == null) return null;
    return CoachNote(text: text, coachName: _str(json['coachName']) ?? '', at: _date(json['at']));
  }

  Map<String, dynamic> toJson() => {'text': text, 'coachName': coachName, 'at': at?.toUtc().toIso8601String()};
}
