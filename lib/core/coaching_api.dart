import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/coaching.dart';
import 'api_client.dart';

/// The HTTP verbs the coaching screens need; tests swap in a fake.
abstract class CoachingTransport {
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query});
  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body);
  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body);
  Future<Map<String, dynamic>> delete(String path);
  Future<Map<String, dynamic>> postFile(String path, {required String field, required List<int> bytes, required String filename});
}

/// [CoachingTransport] over the signed-in [ApiClient] (its token and mobile header).
class ApiCoachingTransport implements CoachingTransport {
  ApiCoachingTransport(this.api);

  final ApiClient api;

  @override
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) => api.get(path, query: query);

  @override
  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) => api.post(path, body);

  @override
  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) => api.put(path, body);

  @override
  Future<Map<String, dynamic>> delete(String path) => api.delete(path);

  @override
  Future<Map<String, dynamic>> postFile(String path, {required String field, required List<int> bytes, required String filename}) =>
      api.postFile(path, field: field, bytes: bytes, filename: filename);
}

/// A tick save waiting for the network: the whole log body (saves are idempotent upserts, so only the latest
/// body per plan and day matters).
class PendingLog {
  const PendingLog({required this.kind, required this.body});

  /// "workout" or "nutrition".
  final String kind;
  final Map<String, dynamic> body;

  String get key => '$kind|${body['planId']}|${body['date']}';
  String get path => kind == 'workout' ? '/member-portal/coaching/workout-log' : '/member-portal/coaching/nutrition-log';

  Map<String, dynamic> toJson() => {'kind': kind, 'body': body};

  static PendingLog? fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    final body = json['body'];
    if (body is! Map<String, dynamic>) return null;
    final kind = json['kind'] == 'nutrition' ? 'nutrition' : 'workout';
    return PendingLog(kind: kind, body: body);
  }
}

/// Small local store for the coaching screens: queued tick saves and the last "today" answer, so the member can
/// tick at the gym without signal. Keys are per member, so another member on the same phone never sees them.
class CoachingStore {
  CoachingStore(this.memberKey);

  final String memberKey;

  String get _queueKey => 'forma_coaching_${memberKey}_queue';
  String _todayKey(String date) => 'forma_coaching_${memberKey}_today_$date';
  String get _lastTodayKey => 'forma_coaching_${memberKey}_today_last';

  Future<List<PendingLog>> readQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_queueKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).map(PendingLog.fromJson).whereType<PendingLog>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeQueue(List<PendingLog> queue) async {
    final prefs = await SharedPreferences.getInstance();
    if (queue.isEmpty) {
      await prefs.remove(_queueKey);
    } else {
      await prefs.setString(_queueKey, jsonEncode([for (final p in queue) p.toJson()]));
    }
  }

  Future<void> cacheToday(Map<String, dynamic> json, {required bool isToday}) async {
    final prefs = await SharedPreferences.getInstance();
    final date = json['date']?.toString();
    final raw = jsonEncode(json);
    if (date != null) await prefs.setString(_todayKey(date), raw);
    if (isToday) await prefs.setString(_lastTodayKey, raw);
  }

  Future<Map<String, dynamic>?> cachedToday(String? date) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(date == null ? _lastTodayKey : _todayKey(date));
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}

/// Result of loading Today: the data, and whether it came from the phone because the network failed.
class TodayResult {
  const TodayResult(this.today, {this.offline = false});

  final CoachingToday today;
  final bool offline;
}

/// What happened to a tick save.
enum SaveOutcome {
  /// The server has it.
  saved,

  /// No connection: kept on the phone and sent later.
  queued,

  /// The server refused it (plan updated, day too old, ...); the screen should reload.
  rejected,
}

/// The coaching API for the member app (/member-portal/coaching/*), with an offline queue for ticks.
class CoachingApi {
  CoachingApi({required this.transport, required this.store, this.onApiError});

  final CoachingTransport transport;
  final CoachingStore store;

  /// Lets the session react to a signed-out or switched-off answer (sign out, refresh tabs).
  final Future<void> Function(ApiException e)? onApiError;

  static const _base = '/member-portal/coaching';

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      if (onApiError != null && (e.isAuthError || e.endsSession || e.isModuleDisabled || e.isMembersOnly)) {
        await onApiError!(e);
      }
      rethrow;
    }
  }

  /// Today's (or [date]'s) workout and meals. Sends queued ticks first; offline, falls back to the last answer
  /// saved on the phone with the queued ticks applied.
  Future<TodayResult> today({String? date, String? dayKey}) async {
    await flush();
    try {
      final json = await _guard(() => transport.get('$_base/today', query: {'date': ?date, 'dayKey': ?dayKey}));
      await store.cacheToday(json, isToday: date == null || date == json['today']);
      return TodayResult(await _withQueued(CoachingToday.fromJson(json)));
    } on ApiException catch (e) {
      if (e.statusCode != 0) rethrow;
      final cached = await store.cachedToday(date);
      if (cached == null) rethrow;
      return TodayResult(await _withQueued(CoachingToday.fromJson(cached)), offline: true);
    }
  }

  /// Lays ticks that are still waiting to be sent over what the server (or cache) returned.
  Future<CoachingToday> _withQueued(CoachingToday t) async {
    final queue = await store.readQueue();
    if (queue.isEmpty) return t;
    var workout = t.workout;
    var nutrition = t.nutrition;
    for (final p in queue) {
      if (p.body['date'] != t.date) continue;
      if (p.kind == 'workout' && workout.plan?.id == p.body['planId'] && workout.day?.key == p.body['dayKey']) {
        final ticks = WorkoutTicks.fromJson(p.body['entries']);
        workout = WorkoutToday(
          available: workout.available,
          reason: workout.reason,
          plan: workout.plan,
          restDay: workout.restDay,
          day: workout.day,
          days: workout.days,
          completedAt: workout.completedAt,
          ticks: ticks,
        );
      } else if (p.kind == 'nutrition' && nutrition.plan?.id == p.body['planId'] && nutrition.dayType?.key == p.body['dayTypeKey']) {
        nutrition = NutritionToday(
          available: nutrition.available,
          reason: nutrition.reason,
          plan: nutrition.plan,
          tolerancePct: nutrition.tolerancePct,
          dayType: nutrition.dayType,
          ticks: MealTicks.fromJson(p.body['meals']),
        );
      }
    }
    return CoachingToday(date: t.date, today: t.today, workout: workout, nutrition: nutrition);
  }

  Future<SaveOutcome> saveWorkout({required PlanHeader plan, required String dayKey, required String date, required WorkoutTicks ticks}) =>
      _save(
        PendingLog(
          kind: 'workout',
          body: {'planId': plan.id, 'planVersion': plan.version, 'dayKey': dayKey, 'date': date, 'entries': ticks.toJson()},
        ),
      );

  Future<SaveOutcome> saveNutrition({
    required PlanHeader plan,
    required String dayTypeKey,
    required String date,
    required MealTicks ticks,
  }) => _save(
    PendingLog(
      kind: 'nutrition',
      body: {'planId': plan.id, 'planVersion': plan.version, 'dayTypeKey': dayTypeKey, 'date': date, 'meals': ticks.toJson()},
    ),
  );

  /// One queue reader-writer at a time, across every [CoachingApi] on the phone: a flush and a save that overlap
  /// would each write back their own copy of the queue and drop the other's ticks.
  static Future<void>? _queueBusy;

  Future<T> _serial<T>(Future<T> Function() task) async {
    while (_queueBusy != null) {
      await _queueBusy;
    }
    final done = Completer<void>();
    _queueBusy = done.future;
    try {
      return await task();
    } finally {
      _queueBusy = null;
      done.complete();
    }
  }

  Future<SaveOutcome> _save(PendingLog log) => _serial(() => _saveNow(log));

  Future<SaveOutcome> _saveNow(PendingLog log) async {
    try {
      await _guard(() => transport.put(log.path, log.body));
      await _dequeue(log.key);
      return SaveOutcome.saved;
    } on ApiException catch (e) {
      if (e.statusCode == 0) {
        await _enqueue(log);
        return SaveOutcome.queued;
      }
      await _dequeue(log.key);
      if (e.isAuthError || e.endsSession || e.isModuleDisabled) rethrow;
      return SaveOutcome.rejected;
    }
  }

  Future<void> _enqueue(PendingLog log) async {
    final queue = await store.readQueue();
    queue.removeWhere((p) => p.key == log.key);
    queue.add(log);
    await store.writeQueue(queue);
  }

  Future<void> _dequeue(String key) async {
    final queue = await store.readQueue();
    final before = queue.length;
    queue.removeWhere((p) => p.key == key);
    if (queue.length != before) await store.writeQueue(queue);
  }

  /// Number of tick saves still waiting for the network.
  Future<int> pendingCount() async => (await store.readQueue()).length;

  /// Sends queued tick saves, oldest first. Stops at the first network failure; drops saves the server refuses
  /// (a plan that changed or a day that is too old cannot be fixed by retrying).
  Future<void> flush() => _serial(_flushNow);

  Future<void> _flushNow() async {
    final queue = await store.readQueue();
    if (queue.isEmpty) return;
    final left = <PendingLog>[];
    var offline = false;
    for (final p in queue) {
      if (offline) {
        left.add(p);
        continue;
      }
      try {
        await _guard(() => transport.put(p.path, p.body));
      } on ApiException catch (e) {
        if (e.statusCode == 0) {
          offline = true;
          left.add(p);
        } else if (e.isAuthError || e.endsSession) {
          return; // signed out: the store is about to change owner anyway
        }
      }
    }
    await store.writeQueue(left);
  }

  Future<CoachingPlans> plans() async => CoachingPlans.fromJson(await _guard(() => transport.get('$_base/plans')));

  Future<ExerciseDetail> exerciseDetail(PlanExercise ex) async => ExerciseDetail.fromJson(
    await _guard(() => transport.get('$_base/exercises/${Uri.encodeComponent(ex.exerciseKind!)}/${Uri.encodeComponent(ex.exerciseId!)}')),
  );

  Future<CoachingHistory> history({String? from, String? to}) async =>
      CoachingHistory.fromJson(await _guard(() => transport.get('$_base/history', query: {'from': ?from, 'to': ?to})));

  Future<MeasurementList> measurements() async => MeasurementList.fromJson(await _guard(() => transport.get('$_base/measurements')));

  Future<Measurement> addMeasurement(NewMeasurement m) async =>
      Measurement.fromJson(await _guard(() => transport.post('$_base/measurements', m.toJson())));

  /// Reads an InBody printout (photo or PDF) into a draft the member checks before saving. Saves nothing.
  Future<InbodyScan> scanMeasurement(List<int> bytes, String filename) async => InbodyScan.fromJson(
    await _guard(() => transport.postFile('$_base/measurements/scan', field: 'file', bytes: bytes, filename: filename)),
  );

  /// Keeps the printout with the entry the member saved.
  Future<void> attachMeasurementScan(String id, List<int> bytes, String filename) =>
      _guard(() => transport.postFile('$_base/measurements/$id/scan', field: 'file', bytes: bytes, filename: filename));

  Future<void> deleteMeasurement(String id) => _guard(() => transport.delete('$_base/measurements/$id'));
}
