import 'coaching.dart' show DateKey;

/// One workout the member's watch or phone recorded.
class HealthWorkout {
  const HealthWorkout({required this.type, required this.startAt, required this.minutes, this.kcal});

  /// The health package's name for it, e.g. "RUNNING".
  final String type;
  final DateTime startAt;
  final int minutes;
  final int? kcal;

  DateTime get endAt => startAt.add(Duration(minutes: minutes));

  factory HealthWorkout.fromJson(Map<String, dynamic> json) => HealthWorkout(
    type: '${json['type']}',
    startAt: DateTime.tryParse('${json['startAt']}')?.toLocal() ?? DateTime(1970),
    minutes: _int(json['minutes']) ?? 0,
    kcal: _int(json['kcal']),
  );

  Map<String, dynamic> toJson() => {
    'type': type,
    'startAt': startAt.toUtc().toIso8601String(),
    'minutes': minutes,
    'kcal': ?kcal,
  };
}

/// One day's totals. Null means no data, which is not the same as zero.
class HealthDay {
  const HealthDay({
    required this.date,
    this.steps,
    this.activeKcal,
    this.sleepMinutes,
    this.avgHeartRate,
    this.restingHeartRate,
    this.workouts = const [],
    this.sources = const [],
    this.syncedAt,
  });

  /// The phone's calendar day, "YYYY-MM-DD".
  final String date;
  final int? steps;
  final int? activeKcal;

  /// The night that ended on [date], and naps in it.
  final int? sleepMinutes;
  final int? avgHeartRate;
  final int? restingHeartRate;
  final List<HealthWorkout> workouts;

  /// Apps the numbers came from ("Samsung Health").
  final List<String> sources;
  final DateTime? syncedAt;

  DateTime get day => DateKey.parse(date);

  bool get isEmpty =>
      steps == null &&
      activeKcal == null &&
      sleepMinutes == null &&
      avgHeartRate == null &&
      restingHeartRate == null &&
      workouts.isEmpty;

  factory HealthDay.fromJson(Map<String, dynamic> json) => HealthDay(
    date: '${json['date']}',
    steps: _int(json['steps']),
    activeKcal: _int(json['activeKcal']),
    sleepMinutes: _int(json['sleepMinutes']),
    avgHeartRate: _int(json['avgHeartRate']),
    restingHeartRate: _int(json['restingHeartRate']),
    workouts: [
      for (final w in json['workouts'] as List? ?? const [])
        if (w is Map<String, dynamic>) HealthWorkout.fromJson(w),
    ],
    sources: (json['sources'] as List? ?? const []).whereType<String>().toList(),
    syncedAt: DateTime.tryParse('${json['syncedAt']}')?.toLocal(),
  );

  /// Newest first, as the server sends them.
  static List<HealthDay> listFromJson(Map<String, dynamic> json) => [
    for (final d in json['days'] as List? ?? const [])
      if (d is Map<String, dynamic>) HealthDay.fromJson(d),
  ];

  /// What the server saves; a value without data is left out.
  Map<String, dynamic> toJson() => {
    'date': date,
    'steps': ?steps,
    'activeKcal': ?activeKcal,
    'sleepMinutes': ?sleepMinutes,
    'avgHeartRate': ?avgHeartRate,
    'restingHeartRate': ?restingHeartRate,
    if (workouts.isNotEmpty) 'workouts': [for (final w in workouts) w.toJson()],
    if (sources.isNotEmpty) 'sources': sources,
  };
}

int? _int(dynamic v) => v is num ? v.toInt() : null;
