/// My training: the workouts a member logs on their own, with records, tips and the PT preview.
///
/// Parsed from /member-portal/training/*. Lenient like models/coaching.dart: a missing field gets a safe default.
library;

import 'dart:math' as math;

import 'coaching.dart';

int? _int(dynamic v) => v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));
double? _num(dynamic v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

Map<String, dynamic> _map(dynamic v) => v is Map<String, dynamic> ? v : const {};
List<Map<String, dynamic>> _list(dynamic v) => (v is List ? v : const []).whereType<Map<String, dynamic>>().toList();
List<String> _strings(dynamic v) => (v is List ? v : const []).map(_str).whereType<String>().toList();

/// What a set of an exercise is measured in.
enum TrackingType {
  repsWeight('reps_weight'),
  reps('reps'),
  time('time'),
  distanceTime('distance_time');

  const TrackingType(this.wire);
  final String wire;

  static TrackingType parse(dynamic v) => values.firstWhere((t) => t.wire == v, orElse: () => repsWeight);
}

class TrainingSet {
  const TrainingSet({this.reps, this.weightKg, this.durationSec, this.distanceM});

  final int? reps;
  final double? weightKg;
  final int? durationSec;
  final double? distanceM;

  factory TrainingSet.fromJson(Map<String, dynamic> json) => TrainingSet(
    reps: _int(json['reps']),
    weightKg: _num(json['weightKg']),
    durationSec: _int(json['durationSec']),
    distanceM: _num(json['distanceM']),
  );

  Map<String, dynamic> toJson() => {
    if (reps != null) 'reps': reps,
    if (weightKg != null) 'weightKg': weightKg,
    if (durationSec != null) 'durationSec': durationSec,
    if (distanceM != null) 'distanceM': distanceM,
  };

  /// Has the numbers this kind of exercise needs (the server checks the same).
  bool isFilled(TrackingType type) => switch (type) {
    TrackingType.time => (durationSec ?? 0) > 0,
    TrackingType.distanceTime => (distanceM ?? 0) > 0 || (durationSec ?? 0) > 0,
    _ => (reps ?? 0) > 0,
  };

  /// How good the set is, to compare within one exercise; 0 when there is nothing to compare.
  /// Same rule as the server's setScore (services/coaching/trainingInsights.js): keep them in step.
  double score(TrackingType type) => switch (type) {
    TrackingType.reps => (reps ?? 0).toDouble(),
    TrackingType.time => (durationSec ?? 0).toDouble(),
    TrackingType.distanceTime => distanceM ?? 0,
    TrackingType.repsWeight => (reps ?? 0) > 0 ? (weightKg ?? 0) * (1 + math.min(reps!, 12) / 30) : 0,
  };
}

/// An exercise from the library, as the picker shows it.
class LibraryExercise {
  const LibraryExercise({required this.id, required this.name, this.primaryMuscle, this.trackingType = TrackingType.repsWeight, this.thumbnailUrl});

  final String id;
  final LocalName name;
  final String? primaryMuscle;
  final TrackingType trackingType;
  final String? thumbnailUrl;

  factory LibraryExercise.fromJson(Map<String, dynamic> json) => LibraryExercise(
    id: '${json['id'] ?? json['exerciseId'] ?? ''}',
    name: LocalName.fromJson(json['name']),
    primaryMuscle: _str(json['primaryMuscle']),
    trackingType: TrackingType.parse(json['trackingType']),
    thumbnailUrl: _str(json['thumbnailUrl']),
  );
}

class ExercisePage {
  const ExercisePage({this.exercises = const [], this.hasMore = false});

  final List<LibraryExercise> exercises;
  final bool hasMore;

  factory ExercisePage.fromJson(Map<String, dynamic> json) =>
      ExercisePage(exercises: _list(json['exercises']).map(LibraryExercise.fromJson).toList(), hasMore: json['hasMore'] == true);
}

class LoggedExercise {
  const LoggedExercise({required this.exercise, required this.sets});

  final LibraryExercise exercise;
  final List<TrainingSet> sets;

  factory LoggedExercise.fromJson(Map<String, dynamic> json) =>
      LoggedExercise(exercise: LibraryExercise.fromJson(json), sets: _list(json['sets']).map(TrainingSet.fromJson).toList());

  Map<String, dynamic> toJson() => {
    'exerciseId': exercise.id,
    // Not read by the server: they let a workout still waiting on the phone show its names.
    'name': {'en': exercise.name.en, 'ar': exercise.name.ar},
    'trackingType': exercise.trackingType.wire,
    'sets': [for (final s in sets) s.toJson()],
  };
}

class OwnWorkout {
  const OwnWorkout({
    required this.id,
    required this.date,
    this.title = '',
    this.notes = '',
    this.exercises = const [],
    this.pending = false,
    this.feedback,
  });

  /// Made on the phone, so a workout sent twice stays one workout.
  final String id;
  final String date;
  final String title;
  final String notes;
  final List<LoggedExercise> exercises;

  /// Still waiting on the phone for a connection.
  final bool pending;

  /// The coach's note, while the member has PT. Never sent by the phone.
  final CoachNote? feedback;

  factory OwnWorkout.fromJson(Map<String, dynamic> json, {bool pending = false}) => OwnWorkout(
    id: '${json['id'] ?? ''}',
    date: _str(json['date']) ?? '',
    title: _str(json['title']) ?? '',
    notes: _str(json['notes']) ?? '',
    exercises: _list(json['exercises']).map(LoggedExercise.fromJson).toList(),
    pending: pending,
    feedback: CoachNote.fromJson(json['feedback']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'title': title,
    'notes': notes,
    'exercises': [for (final e in exercises) e.toJson()],
  };
}

class TrainingRecord {
  const TrainingRecord({this.exerciseId = '', this.beatsEarlier = false, required this.name, required this.trackingType, required this.set, required this.date});

  final String exerciseId;

  /// Better than an earlier time, not just the first one. False from older servers.
  final bool beatsEarlier;
  final LocalName name;
  final TrackingType trackingType;
  final TrainingSet set;
  final String date;

  factory TrainingRecord.fromJson(Map<String, dynamic> json) => TrainingRecord(
    exerciseId: '${json['exerciseId'] ?? ''}',
    beatsEarlier: json['beatsEarlier'] == true,
    name: LocalName.fromJson(json['name']),
    trackingType: TrackingType.parse(json['trackingType']),
    set: TrainingSet.fromJson(_map(json['set'])),
    date: _str(json['date']) ?? '',
  );
}

/// A set that beat the member's best so far.
typedef NewRecord = ({LibraryExercise exercise, TrainingSet before, TrainingSet set});

enum InsightType {
  record('record'),
  stall('stall'),
  weightFlat('weight_flat'),
  noPlan('no_plan'),
  streak('streak');

  const InsightType(this.wire);
  final String wire;

  /// Null for a kind this app version doesn't know: it is skipped.
  static InsightType? parse(dynamic v) => values.where((t) => t.wire == v).firstOrNull;
}

class TrainingInsight {
  const TrainingInsight({
    required this.type,
    this.offerPt = false,
    this.exercise = const LocalName(),
    this.trackingType = TrackingType.repsWeight,
    this.set,
    this.days = 0,
    this.visits = 0,
    this.weeks = 0,
  });

  final InsightType type;
  final bool offerPt;
  final LocalName exercise;
  final TrackingType trackingType;
  final TrainingSet? set;
  final int days;
  final int visits;
  final int weeks;

  static TrainingInsight? fromJson(Map<String, dynamic> json) {
    final type = InsightType.parse(json['type']);
    if (type == null) return null;
    return TrainingInsight(
      type: type,
      offerPt: json['offerPt'] == true,
      exercise: LocalName.fromJson(json['exercise']),
      trackingType: TrackingType.parse(json['trackingType']),
      set: json['set'] is Map<String, dynamic> ? TrainingSet.fromJson(json['set']) : null,
      days: _int(json['days']) ?? 0,
      visits: _int(json['visits']) ?? 0,
      weeks: _int(json['weeks']) ?? 0,
    );
  }
}

class TrainingOverview {
  const TrainingOverview({
    required this.today,
    this.hasPt = false,
    this.workouts = const [],
    this.records = const [],
    this.insights = const [],
    this.streakWeeks,
    this.visits,
    this.nextMilestone,
  });

  final String today;
  final bool hasPt;

  /// Newest first.
  final List<OwnWorkout> workouts;
  final List<TrainingRecord> records;
  final List<TrainingInsight> insights;

  /// Null when the gym has records and streaks off.
  final int? streakWeeks;
  final int? visits;
  final int? nextMilestone;

  factory TrainingOverview.fromJson(Map<String, dynamic> json) {
    final milestone = _map(json['milestone']);
    return TrainingOverview(
      today: _str(json['today']) ?? DateKey.of(DateTime.now()),
      hasPt: json['hasPt'] == true,
      workouts: _list(json['workouts']).map(OwnWorkout.fromJson).toList(),
      records: _list(json['records']).map(TrainingRecord.fromJson).toList(),
      insights: _list(json['insights']).map(TrainingInsight.fromJson).whereType<TrainingInsight>().toList(),
      streakWeeks: _int(json['streakWeeks']),
      visits: _int(milestone['visits']),
      nextMilestone: _int(milestone['next']),
    );
  }

  /// What [workout] beats. Empty when the gym has records off. An exercise with no known best is not a record:
  /// it is its first time, or its best is past the server's list.
  List<NewRecord> recordsIn(OwnWorkout workout) {
    if (streakWeeks == null) return const [];
    TrainingSet? best(TrackingType type, Iterable<TrainingSet> sets) {
      TrainingSet? top;
      for (final s in sets) {
        if (s.score(type) > (top?.score(type) ?? 0)) top = s;
      }
      return top;
    }

    Iterable<TrainingSet> setsOf(OwnWorkout w, String id) => w.exercises.where((e) => e.exercise.id == id).expand((e) => e.sets);

    final found = <NewRecord>[];
    for (final MapEntry(key: id, value: exercise) in {for (final e in workout.exercises) e.exercise.id: e.exercise}.entries) {
      final type = exercise.trackingType;
      final before = best(type, [
        for (final r in records)
          if (r.exerciseId == id) r.set,
        // Workouts still waiting on the phone are not in the server's records yet.
        for (final w in workouts)
          if (w.id != workout.id) ...setsOf(w, id),
      ]);
      final now = best(type, setsOf(workout, id));
      if (before != null && now != null && now.score(type) > before.score(type)) {
        found.add((exercise: exercise, before: before, set: now));
      }
    }
    return found;
  }

  TrainingOverview withWorkouts(List<OwnWorkout> list) => TrainingOverview(
    today: today,
    hasPt: hasPt,
    workouts: list,
    records: records,
    insights: insights,
    streakWeeks: streakWeeks,
    visits: visits,
    nextMilestone: nextMilestone,
  );
}

class CoachProfile {
  const CoachProfile({
    required this.id,
    required this.name,
    this.photoUrl,
    this.bio = '',
    this.specialties = const [],
    this.certificates = const [],
    this.results = const [],
  });

  final String id;
  final String name;
  final String? photoUrl;
  final String bio;
  final List<String> specialties;
  final List<String> certificates;
  final List<String> results;

  factory CoachProfile.fromJson(Map<String, dynamic> json) => CoachProfile(
    id: '${json['id'] ?? ''}',
    name: _str(json['name']) ?? '',
    photoUrl: _str(json['photoUrl']),
    bio: _str(json['bio']) ?? '',
    specialties: _strings(json['specialties']),
    certificates: _strings(json['certificates']),
    results: _strings(json['results']),
  );
}

enum InterestStatus {
  none,
  pending,
  assigned,
  declined;

  static InterestStatus parse(dynamic v) => values.asNameMap()[v] ?? none;
}

/// Where the member's "I'm interested in PT" stands.
class PtInterest {
  const PtInterest({this.hasPt = false, this.canAsk = false, this.status = InterestStatus.none, this.coachName, this.note = ''});

  final bool hasPt;
  final bool canAsk;
  final InterestStatus status;
  final String? coachName;
  final String note;

  factory PtInterest.fromJson(dynamic json) {
    final m = _map(json);
    return PtInterest(
      hasPt: m['hasPt'] == true,
      canAsk: m['canAsk'] == true,
      status: InterestStatus.parse(m['status']),
      coachName: _str(m['coachName']),
      note: _str(m['note']) ?? '',
    );
  }
}

class PtPreview {
  const PtPreview({this.coaches = const [], this.ownCoachOnly = false, this.interest = const PtInterest()});

  final List<CoachProfile> coaches;

  /// [coaches] is just the member's own coach, because the gym shows nobody else. Empty when nobody is linked yet.
  final bool ownCoachOnly;
  final PtInterest interest;

  factory PtPreview.fromJson(Map<String, dynamic> json) => PtPreview(
    coaches: _list(json['coaches']).map(CoachProfile.fromJson).toList(),
    ownCoachOnly: json['ownCoachOnly'] == true,
    interest: PtInterest.fromJson(json['interest']),
  );
}

/// Coaching → My coach (/member-portal/coaching/coach).
class CoachSection {
  const CoachSection({this.coach, this.notes = const [], this.renewal});

  /// Null until a coach is linked to the member.
  final CoachProfile? coach;
  final List<CoachNoteEntry> notes;

  /// Set when PT is about to run out (2 sessions or fewer, or ending within a week).
  final PtRenewal? renewal;

  factory CoachSection.fromJson(Map<String, dynamic> json) => CoachSection(
    coach: json['coach'] is Map<String, dynamic> ? CoachProfile.fromJson(json['coach']) : null,
    renewal: json['renewal'] is Map<String, dynamic> ? PtRenewal.fromJson(json['renewal']) : null,
    notes: [
      for (final n in _list(json['notes']))
        if (CoachNote.fromJson(n['feedback']) case final note?)
          CoachNoteEntry(date: _str(n['date']) ?? '', title: _str(n['title']) ?? '', note: note),
    ],
  );
}

/// One note with the workout it is about.
class CoachNoteEntry {
  const CoachNoteEntry({required this.date, required this.note, this.title = ''});

  final String date;
  final String title;
  final CoachNote note;
}


/// A short video the member sent their coach. Deleted on [deletesOn] (null when the gym keeps clips).
class FormClip {
  const FormClip({required this.id, this.exercise = '', this.note = '', this.status = 'ready', this.createdAt, this.deletesOn, this.feedback});

  final String id;
  final String status;

  /// The coach deleted the video once it was no longer needed; their note stays.
  bool get videoRemoved => status == 'removed';
  final String exercise;
  final String note;
  final DateTime? createdAt;
  final DateTime? deletesOn;
  final CoachNote? feedback;

  factory FormClip.fromJson(Map<String, dynamic> json) => FormClip(
    id: _str(json['id']) ?? '',
    exercise: _str(json['exercise']) ?? '',
    note: _str(json['note']) ?? '',
    status: _str(json['status']) ?? 'ready',
    createdAt: DateTime.tryParse(_str(json['createdAt']) ?? '')?.toLocal(),
    deletesOn: DateTime.tryParse(_str(json['deletesOn']) ?? '')?.toLocal(),
    feedback: CoachNote.fromJson(json['feedback']),
  );
}

/// My coach → form clips. [activePt] is false when the member has no PT now; they can't send new clips then.
class FormClipList {
  const FormClipList({this.activePt = false, this.retentionDays, this.maxSeconds = 30, this.clips = const []});

  final bool activePt;
  final int? retentionDays;
  final int maxSeconds;
  final List<FormClip> clips;

  factory FormClipList.fromJson(Map<String, dynamic> json) => FormClipList(
    activePt: json['activePt'] == true,
    retentionDays: (json['retentionDays'] as num?)?.toInt(),
    maxSeconds: (json['maxSeconds'] as num?)?.toInt() ?? 30,
    clips: [for (final c in _list(json['clips'])) FormClip.fromJson(c)],
  );
}

/// One time the member's coach offers. The app only learns whether it can be booked, never the limit.
class PtTime {
  const PtTime({required this.id, required this.startAt, required this.endAt, this.available = false});

  final String id;
  final DateTime startAt;
  final DateTime endAt;
  final bool available;

  factory PtTime.fromJson(Map<String, dynamic> json) => PtTime(
    id: _str(json['id']) ?? '',
    startAt: DateTime.parse(_str(json['startAt'])!).toLocal(),
    endAt: DateTime.parse(_str(json['endAt'])!).toLocal(),
    available: json['available'] == true,
  );
}

/// A PT booking: booked, attended (checked in), used (coach counted a late cancel or no-show), or missed.
class PtBookingEntry {
  const PtBookingEntry({required this.id, required this.startAt, required this.status, this.canCancel = false});

  final String id;
  final DateTime startAt;
  final String status;
  final bool canCancel;

  factory PtBookingEntry.fromJson(Map<String, dynamic> json) => PtBookingEntry(
    id: _str(json['id']) ?? '',
    startAt: DateTime.parse(_str(json['startAt'])!).toLocal(),
    status: _str(json['status']) ?? 'booked',
    canCancel: json['canCancel'] == true,
  );
}

/// My coach → PT sessions. [reason] says why the member can't book now (PT_REQUIRED, NO_SESSIONS_LEFT, ...).
class PtSessions {
  const PtSessions({this.canBook = false, this.reason, this.sessionsLeft = 0, this.cancelCutoffHours = 12, this.times = const [], this.bookings = const []});

  final bool canBook;
  final String? reason;
  final int sessionsLeft;
  final int cancelCutoffHours;
  final List<PtTime> times;
  final List<PtBookingEntry> bookings;

  factory PtSessions.fromJson(Map<String, dynamic> json) => PtSessions(
    canBook: json['canBook'] == true,
    reason: _str(json['reason']),
    sessionsLeft: (json['sessionsLeft'] as num?)?.toInt() ?? 0,
    cancelCutoffHours: (json['cancelCutoffHours'] as num?)?.toInt() ?? 12,
    times: [for (final t in _list(json['slots'])) PtTime.fromJson(t)],
    bookings: [for (final b in _list(json['bookings'])) PtBookingEntry.fromJson(b)],
  );
}

/// One weekly check-in (PT only): energy, sleep and stress 1-5, optional weight, one comment, and the coach's note.
class WeeklyCheckIn {
  const WeeklyCheckIn({required this.id, required this.weekKey, this.weightKg, this.energy = 3, this.sleep = 3, this.stress = 3, this.comment = '', this.feedback});

  final String id;
  final String weekKey;
  final double? weightKg;
  final int energy;
  final int sleep;
  final int stress;
  final String comment;
  final CoachNote? feedback;

  factory WeeklyCheckIn.fromJson(Map<String, dynamic> json) => WeeklyCheckIn(
    id: _str(json['id']) ?? '',
    weekKey: _str(json['weekKey']) ?? '',
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    energy: (json['energy'] as num?)?.toInt() ?? 3,
    sleep: (json['sleep'] as num?)?.toInt() ?? 3,
    stress: (json['stress'] as num?)?.toInt() ?? 3,
    comment: _str(json['comment']) ?? '',
    feedback: CoachNote.fromJson(json['feedback']),
  );
}

/// My coach → weekly check-in. [current] is this week's, null until the member sends it.
class WeeklyCheckInList {
  const WeeklyCheckInList({this.activePt = false, this.weekKey = '', this.current, this.recent = const []});

  final bool activePt;
  final String weekKey;
  final WeeklyCheckIn? current;
  final List<WeeklyCheckIn> recent;

  factory WeeklyCheckInList.fromJson(Map<String, dynamic> json) => WeeklyCheckInList(
    activePt: json['activePt'] == true,
    weekKey: _str(json['weekKey']) ?? '',
    current: json['current'] is Map<String, dynamic> ? WeeklyCheckIn.fromJson(json['current']) : null,
    recent: [for (final c in _list(json['recent'])) WeeklyCheckIn.fromJson(c)],
  );
}

/// The renew prompt: why it shows and the member's progress since PT started.
class PtRenewal {
  const PtRenewal({required this.reason, this.requested = false, this.sessionsLeft = 0, this.endsOn = '', this.workouts = 0, this.ptSessions = 0, this.records = 0, this.weightChangeKg});

  /// "few_sessions" or "ending_soon".
  final String reason;

  /// The member already asked to renew; the gym will get back to them.
  final bool requested;
  final int sessionsLeft;
  final String endsOn;
  final int workouts;
  final int ptSessions;
  final int records;
  final double? weightChangeKg;

  factory PtRenewal.fromJson(Map<String, dynamic> json) {
    final p = json['progress'] is Map<String, dynamic> ? json['progress'] as Map<String, dynamic> : const <String, dynamic>{};
    return PtRenewal(
      reason: _str(json['reason']) ?? 'few_sessions',
      requested: json['requested'] == true,
      sessionsLeft: (json['sessionsLeft'] as num?)?.toInt() ?? 0,
      endsOn: _str(json['endsOn']) ?? '',
      workouts: (p['workouts'] as num?)?.toInt() ?? 0,
      ptSessions: (p['ptSessions'] as num?)?.toInt() ?? 0,
      records: (p['records'] as num?)?.toInt() ?? 0,
      weightChangeKg: (p['weightChangeKg'] as num?)?.toDouble(),
    );
  }
}

/// One month of PT progress (services/coaching/monthlyReport on the server).
class MonthlyReport {
  const MonthlyReport({
    required this.month,
    this.months = const [],
    this.coach,
    this.ptSessions = 0,
    this.visits = 0,
    this.workouts = 0,
    this.records = const [],
    this.planPct,
    this.mealsPct,
    this.weightStart,
    this.weightEnd,
    this.checkIns = 0,
    this.notes = const [],
  });

  final String month;
  final List<String> months;
  final String? coach;
  final int ptSessions;
  final int visits;
  final int workouts;
  final List<String> records;
  final num? planPct;
  final num? mealsPct;
  final double? weightStart;
  final double? weightEnd;
  final int checkIns;
  final List<CoachNoteEntry> notes;

  factory MonthlyReport.fromJson(Map<String, dynamic> json, {required bool arabic}) {
    final r = json['report'] is Map<String, dynamic> ? json['report'] as Map<String, dynamic> : const <String, dynamic>{};
    final body = r['body'] is Map<String, dynamic> ? r['body'] as Map<String, dynamic> : null;
    double? weight(String side) => ((body?[side] as Map<String, dynamic>?)?['weightKg'] as num?)?.toDouble();
    String name(dynamic n) => n is Map ? (_str(arabic ? n['ar'] : n['en']) ?? _str(n['en']) ?? _str(n['ar']) ?? '') : '';
    return MonthlyReport(
      month: _str(json['month']) ?? '',
      months: [for (final m in (json['months'] is List ? json['months'] as List : const [])) if (m is String) m],
      coach: _str(r['coach']),
      ptSessions: (r['ptSessions'] as num?)?.toInt() ?? 0,
      visits: (r['visits'] as num?)?.toInt() ?? 0,
      workouts: (r['workouts'] as num?)?.toInt() ?? 0,
      records: [for (final rec in _list(r['records'])) name(rec['name'])],
      planPct: r['planPct'] as num?,
      mealsPct: r['mealsPct'] as num?,
      weightStart: weight('start'),
      weightEnd: weight('end'),
      checkIns: ((r['checkIns'] as Map<String, dynamic>?)?['count'] as num?)?.toInt() ?? 0,
      notes: [
        for (final n in _list(r['notes']))
          CoachNoteEntry(date: _str(n['date']) ?? '', note: CoachNote(text: _str(n['text']) ?? '', coachName: _str(n['coachName']) ?? '')),
      ],
    );
  }
}
