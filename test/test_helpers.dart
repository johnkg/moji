import 'dart:io';

import 'package:moji/models/course.dart';
import 'package:moji/models/deck.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/services/course_loader.dart';
import 'package:moji/services/deck_loader.dart';
import 'package:moji/services/progress_store.dart';
import 'package:moji/services/speaker.dart';
import 'package:moji/srs/scheduler.dart';

/// A progress store that keeps everything in memory.
class MemoryStore implements ProgressStore {
  Map<String, CardState> cards = {};
  Set<String> units = {};
  Stats stats = const Stats();

  @override
  Future<Map<String, CardState>> load() async => cards;
  @override
  Future<void> save(Map<String, CardState> progress) async => cards = Map.of(progress);
  @override
  Future<Set<String>> loadCompletedUnits() async => units;
  @override
  Future<void> saveCompletedUnits(Set<String> done) async => units = Set.of(done);
  @override
  Future<Stats> loadStats() async => stats;
  @override
  Future<void> saveStats(Stats value) async => stats = value;
}

class SilentSpeaker implements Speaker {
  @override
  Future<bool> speak(String text, String lang) async => true;
}

List<Course> readAllCourses() => [
      for (final name in courseFiles)
        parseCourse(File('assets/lessons/$name.json').readAsStringSync()),
    ];

List<Deck> readAllDecks() => [
      for (final name in deckFiles) parseDeck(File('assets/decks/$name.json').readAsStringSync()),
    ];
