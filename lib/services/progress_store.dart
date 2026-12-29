import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/stats.dart';
import '../srs/scheduler.dart';

/// Where progress is kept. Swap for SQLite or cloud sync later.
abstract class ProgressStore {
  /// Flashcard review state by card key.
  Future<Map<String, CardState>> load();
  Future<void> save(Map<String, CardState> progress);

  /// Keys of finished lesson units.
  Future<Set<String>> loadCompletedUnits();
  Future<void> saveCompletedUnits(Set<String> units);

  /// XP, level and streak.
  Future<Stats> loadStats();
  Future<void> saveStats(Stats stats);
}

class SharedPrefsProgressStore implements ProgressStore {
  static const String _key = 'progress_v1';
  static const String _unitsKey = 'units_done_v1';
  static const String _statsKey = 'stats_v1';
  static Future<bool> hasSavedStudy() async {
    final prefs = await SharedPreferences.getInstance();
    return [_key, _unitsKey, _statsKey].any(prefs.containsKey);
  }

  @override
  Future<Map<String, CardState>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(key, CardState.fromJson(value as Map<String, dynamic>)),
    );
  }

  @override
  Future<void> save(Map<String, CardState> progress) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(progress.map((key, value) => MapEntry(key, value.toJson())));
    await prefs.setString(_key, encoded);
  }

  @override
  Future<Set<String>> loadCompletedUnits() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_unitsKey) ?? const <String>[]).toSet();
  }

  @override
  Future<void> saveCompletedUnits(Set<String> units) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_unitsKey, units.toList());
  }

  @override
  Future<Stats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_statsKey);
    if (raw == null) return const Stats();
    return Stats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveStats(Stats stats) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_statsKey, jsonEncode(stats.toJson()))) {
      throw StateError('Could not save study data');
    }
  }
}
