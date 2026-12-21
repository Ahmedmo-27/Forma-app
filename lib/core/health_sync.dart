import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/health.dart';
import 'api_client.dart';
import 'phone_health.dart';

/// My health: sends the member's daily totals from the phone's health hub to Forma, after they connect it.
///
/// Connecting belongs to one member on one phone, so another member who signs in on the same phone
/// never uploads its owner's data.
class HealthSync {
  HealthSync(this._api, {PhoneHealth? phone}) : phone = phone ?? PhoneHealth();

  final ApiClient _api;
  final PhoneHealth phone;

  static const path = '/member-portal/health';

  /// Between automatic syncs. Opening My health or pulling to refresh syncs at once.
  static const _every = Duration(minutes: 30);
  static const _allDays = 30;

  /// Always sent again: a watch can hand over its data days late.
  static const _lateDays = 7;

  Future<List<HealthDay>?>? _running;
  bool _stopping = false;

  static String _key(String memberId) => 'forma_member_health_$memberId';

  Future<bool> isConnected(String memberId) async =>
      (await SharedPreferences.getInstance()).containsKey(_key(memberId));

  /// Asks for access and remembers the choice. False when the member allowed nothing (Android).
  Future<bool> connect(String memberId) async {
    if (!await phone.request()) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(memberId), 0);
    return true;
  }

  /// Deletes what Forma saved, then stops syncing. Offline it throws and stays connected.
  Future<void> disconnect(String memberId) async {
    _stopping = true;
    try {
      // A sync still on its way would save the data again.
      await _running?.then((_) {}, onError: (_) {});
      await _api.delete(path);
      await forget(memberId);
    } finally {
      _stopping = false;
    }
  }

  Future<void> forget(String memberId) async => (await SharedPreferences.getInstance()).remove(_key(memberId));

  Future<List<HealthDay>> saved() async => HealthDay.listFromJson(await _api.get(path));

  /// In the background: only when connected and due, and never an error.
  Future<void> syncIfDue(String memberId) async {
    try {
      final last = (await SharedPreferences.getInstance()).getInt(_key(memberId));
      if (last == null) return;
      final age = clock.now().difference(DateTime.fromMillisecondsSinceEpoch(last));
      // A negative age: the phone's clock was set back.
      if (!age.isNegative && age < _every) return;
      await sync(memberId);
    } catch (_) {}
  }

  /// Reads the phone and saves it; the days Forma now has, or null when there was nothing to send.
  Future<List<HealthDay>?> sync(String memberId) =>
      _running ??= _sync(memberId).whenComplete(() => _running = null);

  Future<List<HealthDay>?> _sync(String memberId) async {
    if (_stopping) return null;
    final token = _api.token;
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_key(memberId));
    if (last == null) return null;
    final now = clock.now();
    final since = now.difference(DateTime.fromMillisecondsSinceEpoch(last)).inDays.abs() + 2;
    final days = await phone.read(math.min(_allDays, math.max(_lateDays, since)));
    // Signed out, or someone else signed in, while the phone was being read.
    if (_api.token == null || _api.token != token || _stopping) return null;
    final res = days.isEmpty ? null : await _api.put(path, {'days': [for (final d in days) d.toJson()]});
    await prefs.setInt(_key(memberId), now.millisecondsSinceEpoch);
    return res == null ? null : HealthDay.listFromJson(res);
  }
}
