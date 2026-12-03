import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/models/deck.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/services/progress_store.dart';
import 'package:moji/services/speaker.dart';
import 'package:moji/srs/scheduler.dart';

class _NoStore implements ProgressStore {
  @override
  Future<Map<String, CardState>> load() async => {};
  @override
  Future<void> save(Map<String, CardState> progress) async {}
  @override
  Future<Set<String>> loadCompletedUnits() async => {};
  @override
  Future<void> saveCompletedUnits(Set<String> units) async {}
  @override
  Future<Stats> loadStats() async => const Stats();
  @override
  Future<void> saveStats(Stats stats) async {}
}

class _Silent implements Speaker {
  @override
  Future<bool> speak(String text, String lang) async => true;
}

Deck _deck(String id, String lang, int count) => Deck(
      id: id,
      lang: lang,
      title: id,
      description: '',
      cards: [
        for (var i = 1; i <= count; i++)
          StudyCard(id: '$i', front: '$id$i', reading: 'r$i', meaning: ''),
      ],
    );

void main() {
  final now = DateTime(2026, 3, 10, 12);
  int ms(Duration ago) => now.subtract(ago).millisecondsSinceEpoch;
  CardState state({int lapses = 0, double ease = 2.5, required int dueMs}) => CardState(
        reps: 1,
        lapses: lapses,
        ease: ease,
        intervalDays: 1,
        dueMs: dueMs,
      );

  late AppState app;
  late Deck hira;
  late Deck kata;
  late Deck hanzi;

  setUp(() {
    hira = _deck('hira', 'ja', 6);
    kata = _deck('kata', 'ja', 6);
    hanzi = _deck('hanzi', 'zh', 6);
    app = AppState(store: _NoStore(), speaker: _Silent());
    app.decks = [hira, kata, hanzi];
  });

  test('only reviewed, due cards of that language are used, from every deck', () {
    app.progress['hira:1'] = state(dueMs: ms(const Duration(days: 1)));
    app.progress['kata:1'] = state(dueMs: ms(const Duration(hours: 2)));
    app.progress['hira:2'] = state(dueMs: now.add(const Duration(days: 2)).millisecondsSinceEpoch);
    app.progress['hanzi:1'] = state(dueMs: ms(const Duration(days: 1)));
    // hira:3 was never reviewed, so it is new, not due.

    final ja = app.buildMixedSession('ja', now, rng: math.Random(1));
    expect(ja.map((c) => '${c.deck.id}:${c.card.id}').toSet(), {'hira:1', 'kata:1'});
    expect(app.mixedDueCount('ja', now), 2);

    final zh = app.buildMixedSession('zh', now, rng: math.Random(1));
    expect(zh.map((c) => '${c.deck.id}:${c.card.id}'), ['hanzi:1']);
  });

  test('when there are more due cards than the limit, the ones that need work come first', () {
    // Twelve due cards. Two were forgotten before and one is very overdue.
    for (var i = 1; i <= 6; i++) {
      app.progress['hira:$i'] = state(dueMs: ms(const Duration(hours: 1)));
      app.progress['kata:$i'] = state(dueMs: ms(const Duration(hours: 1)));
    }
    app.progress['hira:1'] = state(lapses: 3, ease: 1.5, dueMs: ms(const Duration(hours: 1)));
    app.progress['kata:2'] = state(lapses: 2, ease: 1.8, dueMs: ms(const Duration(hours: 1)));
    app.progress['kata:3'] = state(dueMs: ms(const Duration(days: 20)));

    final session = app.buildMixedSession('ja', now, maxCards: 5, rng: math.Random(2));
    expect(session.length, 5);
    final keys = session.map((c) => '${c.deck.id}:${c.card.id}').toSet();
    expect(keys, containsAll(['hira:1', 'kata:2', 'kata:3']));
  });

  test('practise-more uses the weakest cards that are not due yet', () {
    final later = now.add(const Duration(days: 3)).millisecondsSinceEpoch;
    app.progress['hira:1'] = state(lapses: 4, ease: 1.4, dueMs: later);
    app.progress['hira:2'] = state(lapses: 1, ease: 2.2, dueMs: later);
    app.progress['kata:1'] = state(dueMs: later); // never forgotten: not weak
    app.progress['kata:2'] = state(lapses: 2, ease: 1.6, dueMs: ms(const Duration(hours: 1))); // due, so not "weak"

    expect(app.weakCards('ja', now).map((c) => '${c.deck.id}:${c.card.id}'), ['hira:1', 'hira:2']);
    final session = app.buildMixedSession('ja', now, practiceMore: true, rng: math.Random(3));
    expect(session.map((c) => '${c.deck.id}:${c.card.id}').toSet(), {'hira:1', 'hira:2'});
  });

  test('an empty library gives an empty session', () {
    expect(app.buildMixedSession('ja', now), isEmpty);
    expect(app.buildMixedSession('zh', now, practiceMore: true), isEmpty);
    expect(app.mixedDueCount('zh', now), 0);
  });

  test('grading a card from a mixed session updates its own deck', () async {
    app.progress['kata:1'] = state(dueMs: ms(const Duration(hours: 2)));
    final item = app.buildMixedSession('ja', now).single;
    await app.grade(item.deck, item.card, Grade.good, now);
    expect(app.progress['kata:1']!.dueMs, greaterThan(now.millisecondsSinceEpoch));
    expect(app.progress.containsKey('hira:1'), isFalse);
  });
}
