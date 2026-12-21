import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/coaching.dart';
import '../models/training.dart';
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

/// Sends a file's bytes to a signed storage link (form clips go straight to storage, not through the API) and
/// returns the ETag storage answered with (each part needs it to be joined). [abort] stops it mid-way.
typedef ClipUploader = Future<String?> Function(String url, Map<String, String> headers, Stream<List<int>> body, int length, {Future<void>? abort});

Future<String?> putToStorage(String url, Map<String, String> headers, Stream<List<int>> body, int length, {Future<void>? abort}) async {
  final request = http.AbortableStreamedRequest('PUT', Uri.parse(url), abortTrigger: abort)
    ..contentLength = length
    ..headers.addAll(headers);
  body.listen(request.sink.add, onError: request.sink.addError, onDone: request.sink.close, cancelOnError: true);
  final http.StreamedResponse res;
  try {
    res = await request.send();
    await res.stream.drain<void>();
  } on http.RequestAbortedException {
    throw const ClipCancelled();
  } catch (_) {
    throw ApiException(0, 'No connection');
  }
  if (res.statusCode >= 300) throw ApiException(res.statusCode, 'Upload failed');
  return res.headers['etag'];
}

/// Bytes [start, end) of the clip file.
typedef ClipReader = Stream<List<int>> Function(int start, int end);

/// The member pressed Cancel while a clip was sending.
class ClipCancelled implements Exception {
  const ClipCancelled();
}

/// Lets the screen stop a clip upload; the part in flight is aborted at once.
class ClipCancel {
  final _done = Completer<void>();
  bool get isCancelled => _done.isCompleted;
  Future<void> get future => _done.future;
  void cancel() {
    if (!_done.isCompleted) _done.complete();
  }
}

/// A save waiting for the network: the whole log body (saves are idempotent upserts, so only the latest body per
/// plan and day, or per own workout, matters).
class PendingLog {
  const PendingLog({required this.kind, required this.body});

  /// "workout", "nutrition", or "training" (a workout the member logged on their own).
  final String kind;
  final Map<String, dynamic> body;

  String get key => kind == 'training' ? trainingKey('${body['id']}') : '$kind|${body['planId']}|${body['date']}';
  String get path => switch (kind) {
    'training' => '/member-portal/training/workouts/${body['id']}',
    'nutrition' => '/member-portal/coaching/nutrition-log',
    _ => '/member-portal/coaching/workout-log',
  };

  static String trainingKey(String id) => 'training|$id';

  Map<String, dynamic> toJson() => {'kind': kind, 'body': body};

  static PendingLog? fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    final body = json['body'];
    if (body is! Map<String, dynamic>) return null;
    final kind = switch (json['kind']) {
      'nutrition' => 'nutrition',
      'training' => 'training',
      _ => 'workout',
    };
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

  String get _trainingKey => 'forma_coaching_${memberKey}_training';

  Future<void> cacheTraining(Map<String, dynamic> json) async =>
      (await SharedPreferences.getInstance()).setString(_trainingKey, jsonEncode(json));

  Future<Map<String, dynamic>?> cachedTraining() => _readJson(_trainingKey);

  /// A new workout being typed, so it survives the phone closing the app.
  String get _draftKey => 'forma_coaching_${memberKey}_workout_draft';

  Future<OwnWorkout?> readDraft() async {
    final json = await _readJson(_draftKey);
    return json == null ? null : OwnWorkout.fromJson(json);
  }

  /// Null clears it.
  Future<void> writeDraft(OwnWorkout? draft) async {
    final prefs = await SharedPreferences.getInstance();
    if (draft == null) {
      await prefs.remove(_draftKey);
    } else {
      await prefs.setString(_draftKey, jsonEncode(draft.toJson()));
    }
  }

  Future<void> cacheToday(Map<String, dynamic> json, {required bool isToday}) async {
    final prefs = await SharedPreferences.getInstance();
    final date = json['date']?.toString();
    final raw = jsonEncode(json);
    if (date != null) await prefs.setString(_todayKey(date), raw);
    if (isToday) await prefs.setString(_lastTodayKey, raw);
    await _pruneOldDays(prefs, DateTime.tryParse('${json['today']}') ?? clock.now());
  }

  /// Days kept on the phone for offline use; older saved days are dropped so the store does not grow forever.
  static const keepDays = 14;

  /// [today] is the gym's day from the server's answer (the phone's clock when missing).
  Future<void> _pruneOldDays(SharedPreferences prefs, DateTime today) async {
    final prefix = _todayKey('');
    final c = DateTime.utc(today.year, today.month, today.day - keepDays);
    final cutoff = '${c.year.toString().padLeft(4, '0')}-${c.month.toString().padLeft(2, '0')}-${c.day.toString().padLeft(2, '0')}';
    for (final key in prefs.getKeys()) {
      // Dates are YYYY-MM-DD, so string order is date order; "last" sorts after any date and stays.
      if (key.startsWith(prefix) && key.substring(prefix.length).compareTo(cutoff) < 0) await prefs.remove(key);
    }
  }

  Future<Map<String, dynamic>?> cachedToday(String? date) => _readJson(date == null ? _lastTodayKey : _todayKey(date));

  Future<Map<String, dynamic>?> _readJson(String key) async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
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
  CoachingApi({
    required this.transport,
    required this.store,
    this.onApiError,
    this.onToday,
    this.plansOn = true,
    this.trainingOn = false,
    this.uploadClip = putToStorage,
  });

  /// The gym's "coaching" module (a coach's plans) and "training" module (My training) are on. Measurements go
  /// through whichever the gym has.
  final bool plansOn;
  final bool trainingOn;

  final CoachingTransport transport;
  final CoachingStore store;
  final ClipUploader uploadClip;

  /// Lets the session react to a signed-out or switched-off answer (sign out, refresh tabs).
  final Future<void> Function(ApiException e)? onApiError;

  /// Today's plan was loaded, or its ticks were saved: the phone's home-screen widget follows.
  final void Function(CoachingToday today)? onToday;

  static const _base = '/member-portal/coaching';
  static const _training = '/member-portal/training';
  String get _measurements => '${plansOn ? _base : _training}/measurements';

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
    final result = await _loadToday(date, dayKey);
    if (result.today.date == result.today.today) onToday?.call(result.today);
    return result;
  }

  Future<TodayResult> _loadToday(String? date, String? dayKey) async {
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
      if (_worthRetrying(e)) {
        await _enqueue(log);
        return SaveOutcome.queued;
      }
      await _dequeue(log.key);
      if (e.isAuthError || e.endsSession || e.isModuleDisabled) rethrow;
      return SaveOutcome.rejected;
    }
  }

  /// No answer, a server problem, or too many requests: the same save can still go through later.
  static bool _worthRetrying(ApiException e) => e.statusCode == 0 || e.statusCode >= 500 || e.statusCode == 429;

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
  /// (a plan that changed or a day that is too old cannot be fixed by retrying), except the member's own workouts.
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
        if (_worthRetrying(e)) {
          offline = e.statusCode == 0;
          left.add(p);
        } else if (e.isAuthError || e.endsSession) {
          return; // signed out: the store is about to change owner anyway
        } else if (p.kind == 'training') {
          left.add(p); // typed by hand: stays in their list as not sent, to fix or delete
        }
      }
    }
    await store.writeQueue(left);
  }

  Future<CoachingPlans> plans() async => CoachingPlans.fromJson(await _guard(() => transport.get('$_base/plans')));

  Future<ExerciseDetail> exerciseDetail(PlanExercise ex) async => ExerciseDetail.fromJson(
    await _guard(() => transport.get('$_base/exercises/${Uri.encodeComponent(ex.exerciseKind!)}/${Uri.encodeComponent(ex.exerciseId!)}')),
  );

  Future<CoachSection> coachSection() async => CoachSection.fromJson(await _guard(() => transport.get('$_base/coach')));

  Future<PtSessions> ptSessions() async => PtSessions.fromJson(await _guard(() => transport.get('$_base/pt-sessions')));

  Future<void> bookPtTime(String slotId) => _guard(() => transport.post('$_base/pt-sessions/slots/$slotId/book', const {}));

  Future<void> cancelPtBooking(String id) => _guard(() => transport.delete('$_base/pt-sessions/bookings/$id'));

  Future<WeeklyCheckInList> weeklyCheckIn() async => WeeklyCheckInList.fromJson(await _guard(() => transport.get('$_base/check-in')));

  Future<void> sendWeeklyCheckIn({required int energy, required int sleep, required int stress, double? weightKg, String comment = ''}) =>
      _guard(() => transport.put('$_base/check-in', {'energy': energy, 'sleep': sleep, 'stress': stress, 'weightKg': weightKg, 'comment': comment}));

  Future<MonthlyReport> monthlyReport({String? month, required bool arabic}) async => MonthlyReport.fromJson(
    await _guard(() => transport.get('$_base/report', query: month == null ? null : {'month': month})),
    arabic: arabic,
  );

  /// Asks the gym to renew PT (the head coach and sales hear about it).
  Future<void> renewPt() => _guard(() => transport.post('$_base/renew', const {}));

  Future<FormClipList> formClips() async => FormClipList.fromJson(await _guard(() => transport.get('$_base/clips')));

  /// Sends a form clip in 5 MB parts, each to its own signed link, then has the server join and check it. A part
  /// that fails is retried alone (3 times, 1/2/4 s apart). Needs a connection the whole time (clips are too big to
  /// queue on the phone); a clip that fails or is cancelled is deleted so its parts don't stay in storage.
  Future<FormClip> sendFormClip({
    required ClipReader read,
    required int sizeBytes,
    int? durationSeconds,
    String exercise = '',
    String note = '',
    void Function(int sent, int total)? onProgress,
    ClipCancel? cancel,
    Duration retryDelay = const Duration(seconds: 1),
  }) async {
    final start = await _guard(() => transport.post('$_base/clips', {
      'exercise': exercise,
      'note': note,
      'sizeBytes': sizeBytes,
      'multipart': true,
      'durationSeconds': ?durationSeconds,
    }));
    final clip = FormClip.fromJson(start['clip'] as Map<String, dynamic>);
    final upload = start['upload'] as Map<String, dynamic>;
    final parts = <Map<String, Object>>[];
    try {
      var offset = 0;
      for (final part in (upload['parts'] as List).cast<Map<String, dynamic>>()) {
        final size = part['size'] as int;
        final from = offset;
        // Counts bytes as they are read, so the bar moves within a part too (a retry starts the part again).
        final body = _counting(() => read(from, from + size), from, sizeBytes, onProgress);
        final etag = await _sendPart(part['url'] as String, body, size, cancel, retryDelay);
        parts.add({'partNumber': part['partNumber'] as int, 'etag': etag});
        offset += size;
        onProgress?.call(offset, sizeBytes);
      }
      if (cancel?.isCancelled ?? false) throw const ClipCancelled();
    } catch (_) {
      // Parts that will never be joined: drop them now. Not after /done fails: the server may have joined the clip
      // and told the coach with only the answer lost (a bad file is deleted there; a half-done one by the hourly job).
      unawaited(deleteFormClip(clip.id).catchError((_) {}));
      rethrow;
    }
    final done = await _guard(() => transport.post('$_base/clips/${clip.id}/done', {'parts': parts}));
    return FormClip.fromJson(done['clip'] as Map<String, dynamic>);
  }

  /// [read] with a running byte count reported from [from].
  static Stream<List<int>> Function() _counting(Stream<List<int>> Function() read, int from, int total, void Function(int, int)? onProgress) =>
      () {
        var sent = from;
        return read().map((chunk) {
          sent += chunk.length;
          onProgress?.call(sent, total);
          return chunk;
        });
      };

  Future<String> _sendPart(String url, Stream<List<int>> Function() body, int size, ClipCancel? cancel, Duration delay) async {
    for (var attempt = 0;; attempt++) {
      if (cancel?.isCancelled ?? false) throw const ClipCancelled();
      try {
        final etag = await uploadClip(url, const {}, body(), size, abort: cancel?.future);
        if (etag == null || etag.isEmpty) throw ApiException(0, 'Upload failed');
        return etag;
      } on ApiException catch (e) {
        // A 4xx (expired or wrong link) won't fix itself; a dropped connection or a 5xx might.
        if (attempt >= 3 || (e.statusCode >= 400 && e.statusCode < 500)) rethrow;
        await Future<void>.delayed(delay * (1 << attempt));
      }
    }
  }

  Future<void> deleteFormClip(String id) => _guard(() => transport.delete('$_base/clips/$id'));

  Future<CoachingHistory> history({String? from, String? to}) async =>
      CoachingHistory.fromJson(await _guard(() => transport.get('$_base/history', query: {'from': ?from, 'to': ?to})));

  Future<MeasurementList> measurements() async => MeasurementList.fromJson(await _guard(() => transport.get(_measurements)));

  Future<Measurement> addMeasurement(NewMeasurement m) async =>
      Measurement.fromJson(await _guard(() => transport.post(_measurements, m.toJson())));

  /// Reads an InBody printout (photo or PDF) into a draft the member checks before saving. Saves nothing.
  Future<InbodyScan> scanMeasurement(List<int> bytes, String filename) async => InbodyScan.fromJson(
    await _guard(() => transport.postFile('$_measurements/scan', field: 'file', bytes: bytes, filename: filename)),
  );

  /// Keeps the printout with the entry the member saved.
  Future<void> attachMeasurementScan(String id, List<int> bytes, String filename) =>
      _guard(() => transport.postFile('$_measurements/$id/scan', field: 'file', bytes: bytes, filename: filename));

  Future<void> deleteMeasurement(String id) => _guard(() => transport.delete('$_measurements/$id'));

  // ── My training ──────────────────────────────────────────────────────────

  /// My training, with workouts still waiting on the phone on top. Offline, the last answer saved on the phone.
  Future<({TrainingOverview overview, bool offline})> training() async {
    await flush();
    Map<String, dynamic> json;
    var offline = false;
    try {
      json = await _guard(() => transport.get(_training));
      await store.cacheTraining(json);
    } on ApiException catch (e) {
      if (e.statusCode != 0) rethrow;
      // Never opened before: still let them log a workout.
      json = await store.cachedTraining() ?? const {};
      offline = true;
    }
    final overview = TrainingOverview.fromJson(json);
    final waiting = [
      for (final p in await store.readQueue())
        if (p.kind == 'training') OwnWorkout.fromJson(p.body, pending: true),
    ];
    if (waiting.isEmpty) return (overview: overview, offline: offline);
    final ids = {for (final w in waiting) w.id};
    final all = [...waiting, ...overview.workouts.where((w) => !ids.contains(w.id))];
    return (overview: overview.withWorkouts(all..sort((a, b) => b.date.compareTo(a.date))), offline: offline);
  }

  Future<ExercisePage> searchExercises(String query, {int page = 1}) async => ExercisePage.fromJson(
    await _guard(() => transport.get('$_training/exercises', query: {if (query.isNotEmpty) 'q': query, 'page': page})),
  );

  Future<SaveOutcome> saveOwnWorkout(OwnWorkout w) => _save(PendingLog(kind: 'training', body: w.toJson()));

  Future<void> deleteOwnWorkout(String id) => _serial(() async {
    // A workout that is only on the phone is still sent the delete: an earlier save may have reached the server.
    await _guard(() => transport.delete('$_training/workouts/$id'));
    await _dequeue(PendingLog.trainingKey(id));
  });

  Future<PtPreview> ptPreview() async => PtPreview.fromJson(await _guard(() => transport.get('$_training/pt')));

  Future<PtInterest> askAboutPt() async =>
      PtInterest.fromJson((await _guard(() => transport.post('$_training/pt/interest', const {})))['interest']);
}
