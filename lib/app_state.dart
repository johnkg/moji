import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'models/course.dart';
import 'models/deck.dart';
import 'models/stats.dart';
import 'services/course_loader.dart';
import 'services/deck_loader.dart';
import 'services/progress_store.dart';
import 'services/speaker.dart';
import 'writing/strokes.dart';
import 'srs/scheduler.dart';

/// A card together with the deck it belongs to, for sessions that mix decks.
class ReviewCard {
  const ReviewCard(this.deck, this.card);

  final Deck deck;
  final StudyCard card;
}

class AppState extends ChangeNotifier {
  AppState({
    required this.store,
    required this.speaker,
    this.scheduler = const Sm2Scheduler(),
  });

  final ProgressStore store;
  final Speaker speaker;
  final Scheduler scheduler;

  List<Course> courses = [];
  List<Deck> decks = [];
  Map<String, CardState> progress = {};
  Set<String> completedUnits = {};
  Stats stats = const Stats();
  StrokeData strokes = StrokeData.empty;

  /// XP for writing one character from memory.
  static const int writeXp = 5;

  /// XP for finishing a unit the first time, and for redoing one.
  static const int unitXp = 20;
  static const int redoXp = 5;

  /// XP for each exercise answered right on the first try.
  static const int exerciseXp = 2;

  /// XP for a flashcard that was not marked Again.
  static const int cardXp = 2;

  Future<void> load() async {
    courses = await loadCourses();
    decks = await loadDecks();
    progress = await store.load();
    completedUnits = await store.loadCompletedUnits();
    stats = await store.loadStats();
    strokes = await loadStrokes();
    notifyListeners();
  }

  // Lessons

  bool isUnitDone(Course course, int unitIndex) {
    return completedUnits.contains(course.keyFor(course.units[unitIndex]));
  }

  /// The first unit is always open; the rest open one at a time.
  bool isUnitUnlocked(Course course, int unitIndex) {
    return unitIndex == 0 || isUnitDone(course, unitIndex - 1);
  }

  /// Marks the unit finished and puts its characters into flashcard review,
  /// due tomorrow. Cards that already have review history are left alone.
  /// [firstTryCorrect] is how many exercises were answered right first time.
  /// Returns the XP earned.
  Future<int> completeUnit(
    Course course,
    LessonUnit unit,
    DateTime now, {
    int firstTryCorrect = 0,
  }) async {
    final wasDone = completedUnits.contains(course.keyFor(unit));
    final earned = (wasDone ? redoXp : unitXp) + firstTryCorrect * exerciseXp;
    completedUnits.add(course.keyFor(unit));
    stats = stats.earn(earned, now);
    for (final item in unit.items) {
      final key = item.card;
      if (key != null && !progress.containsKey(key)) {
        progress[key] = scheduler.review(null, Grade.good, now);
      }
    }
    notifyListeners();
    await store.saveCompletedUnits(completedUnits);
    await store.save(progress);
    await store.saveStats(stats);
    return earned;
  }

  /// Adds XP outside a lesson or review, for example after a writing exercise.
  Future<void> awardXp(int amount, DateTime now) async {
    stats = stats.earn(amount, now);
    notifyListeners();
    await store.saveStats(stats);
  }

  // Flashcards

  bool isNew(Deck deck, StudyCard card) => !progress.containsKey(deck.keyFor(card));

  int newCount(Deck deck) => deck.cards.where((c) => isNew(deck, c)).length;

  int dueCount(Deck deck, DateTime now) {
    return deck.cards.where((c) {
      final state = progress[deck.keyFor(c)];
      return state != null && state.isDue(now);
    }).length;
  }

  /// Due reviews first, then up to [maxNew] new cards in deck order.
  List<StudyCard> buildSession(Deck deck, DateTime now, {int maxNew = 10}) {
    final due = <StudyCard>[];
    final fresh = <StudyCard>[];
    for (final card in deck.cards) {
      final state = progress[deck.keyFor(card)];
      if (state == null) {
        if (fresh.length < maxNew) fresh.add(card);
      } else if (state.isDue(now)) {
        due.add(card);
      }
    }
    return [...due, ...fresh];
  }

  // Mixed review: due cards from every deck of one language.

  /// Cards that were reviewed before and are due now, in [lang].
  List<ReviewCard> dueCards(String lang, DateTime now) {
    return [
      for (final deck in decks.where((d) => d.lang == lang))
        for (final card in deck.cards)
          if (progress[deck.keyFor(card)]?.isDue(now) ?? false) ReviewCard(deck, card),
    ];
  }

  int mixedDueCount(String lang, DateTime now) => dueCards(lang, now).length;

  /// Reviewed cards that are not due yet but have been forgotten before.
  List<ReviewCard> weakCards(String lang, DateTime now) {
    final weak = [
      for (final deck in decks.where((d) => d.lang == lang))
        for (final card in deck.cards)
          if (_isWeak(progress[deck.keyFor(card)], now)) ReviewCard(deck, card),
    ];
    weak.sort((a, b) {
      final sa = progress[a.deck.keyFor(a.card)]!;
      final sb = progress[b.deck.keyFor(b.card)]!;
      final byLapses = sb.lapses.compareTo(sa.lapses);
      return byLapses != 0 ? byLapses : sa.ease.compareTo(sb.ease);
    });
    return weak;
  }

  static bool _isWeak(CardState? state, DateTime now) =>
      state != null && state.lapses > 0 && !state.isDue(now);

  /// A mixed session for [lang]: the due cards that need the most work first
  /// (forgotten before, then most overdue), at most [maxCards], then shuffled.
  /// With [practiceMore], the weakest cards that are not due yet are used instead.
  List<ReviewCard> buildMixedSession(
    String lang,
    DateTime now, {
    int maxCards = 20,
    bool practiceMore = false,
    math.Random? rng,
  }) {
    final random = rng ?? math.Random();
    final List<ReviewCard> picked;
    if (practiceMore) {
      picked = weakCards(lang, now).take(math.min(maxCards, 10)).toList();
    } else {
      final due = dueCards(lang, now);
      double need(ReviewCard c) {
        final state = progress[c.deck.keyFor(c.card)]!;
        final overdueDays = ((now.millisecondsSinceEpoch - state.dueMs) / Duration.millisecondsPerDay)
            .clamp(0, 30)
            .toDouble();
        return state.lapses * 3 + overdueDays + (Sm2Scheduler.startEase - state.ease) * 2;
      }

      due.sort((a, b) => need(b).compareTo(need(a)));
      picked = due.take(maxCards).toList();
    }
    return picked..shuffle(random);
  }

  Future<void> grade(Deck deck, StudyCard card, Grade grade, DateTime now) async {
    final key = deck.keyFor(card);
    progress[key] = scheduler.review(progress[key], grade, now);
    stats = stats.earn(grade == Grade.again ? 0 : cardXp, now);
    notifyListeners();
    await store.save(progress);
    await store.saveStats(stats);
  }
}
