import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../models/coaching.dart' show DateKey;
import '../models/health.dart';

/// Whether this phone's health hub (Apple Health, or Health Connect on Android) can be read.
enum HealthAccess {
  ready,

  /// Android 13 and older without an up-to-date Health Connect app.
  needsApp,

  /// Android only: the member allowed nothing, or took it back. Apple never tells an app this.
  notAllowed,
  unavailable,
}

/// A stretch of recorded sleep. [stages]: false for an Android session as a whole, awake time included.
typedef SleepSpan = ({DateTime from, DateTime to, bool stages});

/// Reads the phone's health hub, which the member's watch app fills. Read-only. Tests replace it.
class PhoneHealth {
  final _health = Health();

  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get _apple => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static const _asleep = [
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_LIGHT,
    HealthDataType.SLEEP_DEEP,
    HealthDataType.SLEEP_REM,
  ];
  static const _daily = [HealthDataType.STEPS, HealthDataType.ACTIVE_ENERGY_BURNED, HealthDataType.HEART_RATE];

  List<HealthDataType> get _sleep => [..._asleep, if (_android) HealthDataType.SLEEP_SESSION];

  List<HealthDataType> get _types => [
    ..._daily,
    HealthDataType.RESTING_HEART_RATE,
    ..._sleep,
    HealthDataType.WORKOUT,
    // A workout's own calories on Android.
    if (_android) HealthDataType.TOTAL_CALORIES_BURNED,
  ];

  Future<HealthAccess> access() async {
    if (_apple) return HealthAccess.ready;
    if (!_android) return HealthAccess.unavailable;
    switch (await _health.getHealthConnectSdkStatus()) {
      case HealthConnectSdkStatus.sdkAvailable:
        for (final type in [..._daily, HealthDataType.SLEEP_SESSION, HealthDataType.WORKOUT]) {
          if (await _health.hasPermissions([type]) == true) return HealthAccess.ready;
        }
        return HealthAccess.notAllowed;
      case HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired:
        return HealthAccess.needsApp;
      case HealthConnectSdkStatus.sdkUnavailable || null:
        return HealthAccess.unavailable;
    }
  }

  /// Opens the system's permission sheet. On iPhone true only means the sheet was answered.
  Future<bool> request() => _health.requestAuthorization(_types);

  Future<void> install() => _health.installHealthConnect();

  /// The last [days] days, newest first; days without any data are left out.
  Future<List<HealthDay>> read(int days) async {
    await _health.configure();
    final now = clock.now();
    DateTime midnight(int ago) => DateTime(now.year, now.month, now.day - ago);
    final sources = <String, Set<String>>{};
    void credit(String date, HealthDataPoint p) {
      for (final id in (p.sourceId.isEmpty ? p.sourceName : p.sourceId).split(', ')) {
        final name = healthSourceName(id);
        if (name != null) (sources[date] ??= {}).add(name);
      }
    }

    // The hub's own daily totals, so steps counted by both a phone and a watch are not added up twice.
    final totals = {for (final type in _daily) type: <String, double>{}};
    for (final type in _daily) {
      for (var ago = 0; ago < days; ago++) {
        // One read per day: the clock change makes some days 23 or 25 hours long.
        final from = midnight(ago);
        final next = midnight(ago - 1);
        final points = await _allowed(
          () => _health.getHealthIntervalDataFromTypes(
            types: [type],
            startDate: from,
            endDate: next.isAfter(now) ? now : next,
            interval: next.difference(from).inSeconds,
          ),
        );
        if (points == null) break; // Not allowed: the same for every other day.
        for (final p in points) {
          final value = p.value;
          if (value is! NumericHealthValue) continue;
          final date = DateKey.of(from);
          totals[type]![date] = (totals[type]![date] ?? 0) + value.numericValue;
          credit(date, p);
        }
      }
    }

    final oldest = midnight(days - 1);
    final resting = <String, List<double>>{};
    for (final p in await _points([HealthDataType.RESTING_HEART_RATE], oldest, now)) {
      final value = p.value;
      if (value is! NumericHealthValue) continue;
      final date = DateKey.of(p.dateFrom);
      (resting[date] ??= []).add(value.numericValue.toDouble());
      credit(date, p);
    }

    final spans = <SleepSpan>[];
    for (final p in await _points(_sleep, oldest.subtract(const Duration(hours: 6)), now)) {
      spans.add((from: p.dateFrom, to: p.dateTo, stages: p.type != HealthDataType.SLEEP_SESSION));
      credit(sleepDate(p.dateFrom), p);
    }
    final sleep = sleepByDate(spans);

    final workouts = <HealthWorkout>[];
    for (final p in await _points([HealthDataType.WORKOUT], oldest, now)) {
      final value = p.value;
      if (value is! WorkoutHealthValue) continue;
      workouts.add(
        HealthWorkout(
          type: value.workoutActivityType.name,
          startAt: p.dateFrom,
          minutes: math.min(1440, p.dateTo.difference(p.dateFrom).inMinutes),
          kcal: value.totalEnergyBurned,
        ),
      );
      credit(DateKey.of(p.dateFrom), p);
    }
    final kept = withoutDoubles(workouts);

    int? total(HealthDataType type, String date) => totals[type]![date]?.round();
    return [
      for (final date in [for (var ago = 0; ago < days; ago++) DateKey.of(midnight(ago))])
        HealthDay(
          date: date,
          steps: total(HealthDataType.STEPS, date),
          activeKcal: total(HealthDataType.ACTIVE_ENERGY_BURNED, date),
          avgHeartRate: total(HealthDataType.HEART_RATE, date),
          restingHeartRate: resting[date] == null
              ? null
              : (resting[date]!.reduce((a, b) => a + b) / resting[date]!.length).round(),
          sleepMinutes: sleep[date],
          // The server takes 20 a day.
          workouts: kept.where((w) => DateKey.of(w.startAt) == date).take(20).toList(),
          sources: (sources[date] ?? const <String>{}).take(10).toList(),
        ),
    ].where((d) => !d.isEmpty).toList();
  }

  Future<List<HealthDataPoint>> _points(List<HealthDataType> types, DateTime from, DateTime to) async =>
      await _allowed(() => _health.getHealthDataFromTypes(types: types, startTime: from, endTime: to)) ?? const [];

  /// Null when the member did not allow this kind of data; any other failure stops the whole read.
  static Future<List<HealthDataPoint>?> _allowed(Future<List<HealthDataPoint>> Function() read) async {
    try {
      return await read();
    } on HealthException catch (e) {
      if (e.errorCode == HealthErrorCode.permissionDenied) return null;
      rethrow;
    }
  }
}

/// The day a sleep belongs to: the one it ends on, for a night that starts at 6 PM or later.
String sleepDate(DateTime from) => DateKey.of(DateTime(from.year, from.month, from.day, from.hour + 6));

/// Minutes asleep per day. Time recorded by two apps counts once, and a session counts as a whole only
/// when no app recorded its stages.
Map<String, int> sleepByDate(List<SleepSpan> spans) {
  final stages = [for (final s in spans) if (s.stages) s];
  final used = [
    ...stages,
    for (final s in spans)
      if (!s.stages && !stages.any((t) => t.from.isBefore(s.to) && t.to.isAfter(s.from))) s,
  ]..sort((a, b) => a.from.compareTo(b.from));
  final seconds = <String, int>{};
  DateTime? end;
  for (final s in used) {
    final from = end != null && end.isAfter(s.from) ? end : s.from;
    if (!s.to.isAfter(from)) continue;
    seconds.update(sleepDate(s.from), (v) => v + s.to.difference(from).inSeconds, ifAbsent: () => s.to.difference(from).inSeconds);
    end = s.to;
  }
  return seconds.map((date, v) => MapEntry(date, math.min(1440, (v / 60).round())));
}

/// Newest first, keeping one of two workouts that share more than half of the shorter one: the same workout
/// often arrives from the watch's app and from another app it is linked to.
List<HealthWorkout> withoutDoubles(List<HealthWorkout> all) {
  final kept = <HealthWorkout>[];
  for (final w in [...all]..sort((a, b) => b.minutes.compareTo(a.minutes))) {
    final double = kept.any((k) {
      final from = w.startAt.isAfter(k.startAt) ? w.startAt : k.startAt;
      final to = w.endAt.isBefore(k.endAt) ? w.endAt : k.endAt;
      return to.difference(from).inMinutes * 2 > w.minutes;
    });
    if (!double) kept.add(w);
  }
  return kept..sort((a, b) => b.startAt.compareTo(a.startAt));
}

/// The watch app's name from its Android package or iPhone bundle id; null for one we don't know.
String? healthSourceName(String id) {
  final key = id.toLowerCase();
  for (final MapEntry(key: start, value: name) in _sourceNames.entries) {
    if (key.startsWith(start)) return name;
  }
  return null;
}

const _sourceNames = {
  'com.apple.health': 'Apple Health',
  'com.sec.android.app.shealth': 'Samsung Health',
  'com.garmin.': 'Garmin Connect',
  'com.huawei.': 'Huawei Health',
  'com.fitbit.': 'Fitbit',
  'com.google.android.apps.fitness': 'Google Fit',
  'com.xiaomi.': 'Mi Fitness',
  'com.huami.': 'Zepp',
  'com.ouraring.': 'Oura',
  'com.whoop.': 'WHOOP',
  'fi.polar.': 'Polar Flow',
  'com.strava': 'Strava',
};
