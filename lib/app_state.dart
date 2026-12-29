import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'conversations/dialogue.dart';
import 'models/badges.dart';
import 'models/course.dart';
import 'models/deck.dart';
import 'models/custom_deck.dart';
import 'backup/backup.dart';
import 'models/stats.dart';
import 'models/quests.dart';
import 'theme/app_theme.dart';
import 'models/story.dart';
import 'speech/speech_check.dart';
import 'services/course_loader.dart';
import 'services/deck_loader.dart';
import 'services/progress_store.dart';
import 'services/speaker.dart';
import 'services/story_loader.dart';
import 'social/social_controller.dart';
import 'writing/strokes.dart';
import 'srs/scheduler.dart';

/// A card together with the deck it belongs to, for sessions that mix decks.
class ReviewCard {
  const ReviewCard(this.deck, this.card);

  final Deck deck;
  final StudyCard card;
}

/// Totals for one language, for the progress screen.
class LanguageSummary {
  const LanguageSummary({
    required this.unitsDone,
    required this.unitsTotal,
    required this.cardsLearned,
    required this.cardsTotal,
    required this.cardsMature,
    required this.cardsDue,
  });

  final int unitsDone;
  final int unitsTotal;

  /// Cards reviewed at least once, out of all cards in the language's decks.
  final int cardsLearned;
  final int cardsTotal;

  /// Cards you can already wait three weeks or more to see again.
  final int cardsMature;
  final int cardsDue;
}

class AppState extends ChangeNotifier {
  AppState({
    required this.store,
    required this.speaker,
    this.scheduler = const Sm2Scheduler(),
    this.listener = const UnavailableListener(),
  });

  /// Tells listeners to redraw, for time passing with nothing else changed
  /// (a new day: today's XP restarts and the streak may be at risk).
  void refresh() => notifyListeners();

  final ProgressStore store;
  final Speaker speaker;
  final Scheduler scheduler;
  final SpeechListener listener;

  /// Friends and the weekly ranking. Null where there is no server.
  SocialController? social;

  /// The light/dark choice. Null in tests that do not care.
  ThemeController? theme;

  List<Dialogue> dialogues = [];
  List<Course> courses = [];
  List<Deck> decks = [];
  List<Story> stories = [];
  Map<String, CardState> progress = {};
  Set<String> completedUnits = {};
  Stats stats = const Stats();
  StrokeData strokes = StrokeData.empty;

  /// XP for writing one character from memory.
  static const int writeXp = 5;

  /// XP for saying a phrase aloud and being understood.
  static const int speakXp = 3;

  /// XP for finishing a unit the first time, and for redoing one.
  static const int unitXp = 20;
  static const int redoXp = 5;

  /// XP for each exercise answered right on the first try.
  static const int exerciseXp = 2;

  /// XP for a flashcard that was not marked Again.
  static const int cardXp = 2;

  // Rewards waiting to be shown on the next finished screen.
  final List<BadgeDef> _pendingBadges = [];
  bool _goalJustMet = false;

  /// Badges earned since the last call. A finished screen shows them once.
  List<BadgeDef> takeNewBadges() {
    final out = List<BadgeDef>.of(_pendingBadges);
    _pendingBadges.clear();
    return out;
  }

  /// True once after the daily goal is reached.
  bool takeGoalMet() {
    final out = _goalJustMet;
    _goalJustMet = false;
    return out;
  }

  /// Adds XP and counters, checks the daily goal and the badges, and keeps the
  /// course last worked on. The caller saves.
  void _record(int xp, DateTime now,
      {int reviews = 0, int written = 0, int spoken = 0, String? course, int recalls = 0, bool claim = false}) {
    final today = Stats.dayKey(now);
    final counted = stats.goalDay == today;
    stats = stats.earn(xp, now, reviews: reviews, written: written, spoken: spoken);
    stats = stats.copyWith(
        quests: stats.quests
            .add(lesson: course != null, recalls: recalls, skill: written > 0 || spoken > 0, claim: claim));
    if (!counted && stats.goalDay == today) _goalJustMet = true;
    if (course != null) stats = stats.copyWith(lastCourse: course);
    final context = BadgeContext(stats: stats, completedUnits: completedUnits, courses: courses);
    final earned = {...stats.badges};
    for (final badge in buildBadges(courses)) {
      if (!earned.contains(badge.id) && badge.earned(context)) {
        earned.add(badge.id);
        _pendingBadges.add(badge);
      }
    }
    if (earned.length != stats.badges.length) stats = stats.copyWith(badges: earned);
    social?.scheduleSync();
  }

  Future<void> startCourse(Course course, int goal) async {
    final selected = stats.copyWith(lang: course.lang, goal: goal, lastCourse: course.id);
    await store.saveStats(selected);
    stats = selected;
    notifyListeners();
  }

  Future<void> setGoal(int goal) async {
    stats = stats.copyWith(goal: goal);
    notifyListeners();
    await store.saveStats(stats);
  }

  Future<void> toggleBookmark(Deck deck, StudyCard card) async {
    final key = deck.keyFor(card);
    final saved = {...stats.bookmarks};
    final removing = saved.remove(key);
    if (!removing) saved.add(key);
    await _saveCollections(saved, [
      for (final d in stats.customDecks) removing ? d.without(key) : d,
    ]);
  }

  Future<void> changeDeck(CustomDeck? previous, CustomDeck? next) async {
    final decks = [...stats.customDecks];
    final index = previous == null ? decks.length : decks.indexOf(previous);
    if (previous != null) {
      if (index < 0 || previous.lang != stats.lang) throw StateError('Deck changed');
      decks.removeAt(index);
    }
    if (next != null) {
      final available = {
        for (final deck in this.decks.where((deck) => deck.lang == stats.lang))
          for (final card in deck.cards) deck.keyFor(card),
        // Keep previously saved IDs even if a content update hides a card.
        if (previous != null) ...previous.keys,
      };
      if (!available.containsAll(next.keys) || next.lang != stats.lang || next.name != next.name.trim() ||
          CustomDeck.nameError(next.name, next.lang, decks) != null ||
          !stats.bookmarks.containsAll(next.keys)) {
        throw ArgumentError('Invalid deck');
      }
      decks.insert(index, next);
    }
    await _saveCollections(stats.bookmarks, decks);
  }

  Future<void> _saveCollections(Set<String> saved, List<CustomDeck> decks) async {
    final before = stats;
    final updated = stats.copyWith(
      bookmarks: Set.unmodifiable(saved), customDecks: List.unmodifiable(decks));
    stats = updated;
    notifyListeners();
    try {
      await store.saveStats(updated);
    } catch (_) {
      if (identical(stats.customDecks, updated.customDecks)) {
        stats = stats.copyWith(bookmarks: before.bookmarks, customDecks: before.customDecks);
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<void> toggleGrammarReadings(String lang) async {
    final hidden = {...stats.hiddenGrammarReadings};
    if (!hidden.remove(lang)) hidden.add(lang);
    final next = Set<String>.unmodifiable(hidden);
    final before = stats.hiddenGrammarReadings;
    stats = stats.copyWith(hiddenGrammarReadings: next);
    notifyListeners();
    try {
      await store.saveStats(stats);
    } catch (_) {
      if (identical(stats.hiddenGrammarReadings, next)) {
        stats = stats.copyWith(hiddenGrammarReadings: before);
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<void> setLanguage(String lang) async {
    if (stats.lang == lang) return;
    stats = stats.copyWith(lang: lang);
    notifyListeners();
    await store.saveStats(stats);
  }

  Future<void> load() async {
    dialogues = await loadDialogues();
    courses = await loadCourses();
    decks = await loadDecks();
    stories = await loadStories();
    progress = await store.load();
    completedUnits = await store.loadCompletedUnits();
    stats = await store.loadStats();
    strokes = await loadStrokes();
    await social?.load();
    notifyListeners();
  }

  // Backup

  /// What is on this device now, as a backup.
  BackupData snapshot() => BackupData(
        progress: Map.of(progress),
        units: Set.of(completedUnits),
        stats: stats,
      );

  /// Replaces what is on this device with [data], saving it first, and returns what was replaced
  /// so the caller can offer an undo.
  Future<BackupData> restore(BackupData data) async {
    final before = snapshot();
    progress = Map.of(data.progress);
    completedUnits = Set.of(data.units);
    stats = data.stats;
    await store.saveCompletedUnits(completedUnits);
    await store.save(progress);
    await store.saveStats(stats);
    notifyListeners();
    social?.scheduleSync();
    return before;
  }

  // Lessons

  bool isUnitDone(Course course, int unitIndex) {
    return completedUnits.contains(course.keyFor(course.units[unitIndex]));
  }

  /// The first unit is always open; the rest open one at a time.
  /// Units finished in the courses of [lang]. It decides which story chapters are open.
  int lessonsDone(String lang) {
    var n = 0;
    for (final course in courses) {
      if (course.lang != lang) continue;
      for (final unit in course.units) {
        if (completedUnits.contains(course.keyFor(unit))) n++;
      }
    }
    return n;
  }

  /// The story for [lang], or null when there is none.
  Story? storyFor(String lang) {
    for (final story in stories) {
      if (story.lang == lang) return story;
    }
    return null;
  }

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
    Set<String> missedCards = const {},
  }) async {
    final wasDone = completedUnits.contains(course.keyFor(unit));
    final earned = (wasDone ? redoXp : unitXp) + firstTryCorrect * exerciseXp;
    completedUnits.add(course.keyFor(unit));
    for (final key in missedCards) {
      _remember(key, false);
    }
    _record(earned, now, course: course.id);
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
  Future<void> awardXp(int amount, DateTime now, {int written = 0, int spoken = 0}) async {
    _record(amount, now, written: written, spoken: spoken);
    notifyListeners();
    await store.saveStats(stats);
  }

  Future<void> saveDialogue(Dialogue scene, int branch, {required bool understood, required bool spoken}) async {
    final marks = {
      ...stats.dialogues,
      scene.ending(branch),
      if (understood) scene.listening,
      if (spoken) scene.spoken
    };
    if (marks.length == stats.dialogues.length) return;
    final updated = stats.copyWith(dialogues: marks);
    await store.saveStats(updated);
    stats = updated;
    notifyListeners();
  }

  Future<bool> claimBonus(DateTime now) async {
    if (!stats.questsAt(now).ready) return false;
    _record(Quests.bonus, now, claim: true);
    notifyListeners();
    await store.saveStats(stats);
    return true;
  }

  void _remember(String key, bool correct) {
    final scores = {...stats.mistakes};
    final score = (scores[key] ?? 0) + (correct ? -1 : 1);
    if (score <= 0) {
      scores.remove(key);
    } else {
      scores[key] = math.min(score, 5);
    }
    stats = stats.copyWith(mistakes: scores);
  }

  /// Extra recall practice never changes the spaced repetition schedule.
  Future<void> recordRecall(ReviewCard item, bool correct, DateTime now) async {
    _remember(item.deck.keyFor(item.card), correct);
    if (correct) _record(1, now, recalls: 1);
    notifyListeners();
    await store.saveStats(stats);
  }

  List<ReviewCard> focusCards(String lang, DateTime now, {bool mistakesOnly = false}) {
    final ranked = <({ReviewCard item, int score})>[];
    for (final deck in decks.where((d) => d.lang == lang)) {
      for (final card in deck.cards) {
        final key = deck.keyFor(card);
        final state = progress[key];
        final misses = stats.mistakes[key] ?? 0;
        if (misses == 0 && (mistakesOnly || state == null)) continue;
        final score = misses * 100 +
            (state?.isDue(now) == true ? 20 : 0) +
            math.min<int>(10, state?.lapses ?? 0) -
            (state?.reps ?? 0).clamp(0, 9);
        ranked.add((item: ReviewCard(deck, card), score: score));
      }
    }
    ranked.sort((a, b) => b.score.compareTo(a.score));
    return ranked.map((entry) => entry.item).toList();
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

  static bool _isWeak(CardState? state, DateTime now) => state != null && state.lapses > 0 && !state.isDue(now);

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
        final overdueDays =
            ((now.millisecondsSinceEpoch - state.dueMs) / Duration.millisecondsPerDay).clamp(0, 30).toDouble();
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
    if (grade != Grade.hard) _remember(key, grade != Grade.again);
    _record(grade == Grade.again ? 0 : cardXp, now, reviews: 1, recalls: grade == Grade.again ? 0 : 1);
    notifyListeners();
    await store.save(progress);
    await store.saveStats(stats);
  }

  // Progress

  /// The next unfinished unit in [lang]: in the course last worked on if it has one, else the
  /// first course that does. Null when everything is finished.
  ({Course course, int index})? nextUnit(String lang) {
    final inLanguage = courses.where((c) => c.lang == lang).toList();
    final last = stats.courseFor(lang);
    final ordered = [
      ...inLanguage.where((c) => c.id == last),
      ...inLanguage.where((c) => c.id != last),
    ];
    for (final course in ordered) {
      for (var i = 0; i < course.units.length; i++) {
        if (!isUnitDone(course, i) && isUnitUnlocked(course, i)) {
          return (course: course, index: i);
        }
      }
    }
    return null;
  }

  int unitsDoneIn(Course course) {
    var done = 0;
    for (var i = 0; i < course.units.length; i++) {
      if (isUnitDone(course, i)) done++;
    }
    return done;
  }

  LanguageSummary summaryFor(String lang, DateTime now) {
    var unitsDone = 0;
    var unitsTotal = 0;
    for (final course in courses.where((c) => c.lang == lang)) {
      unitsTotal += course.units.length;
      unitsDone += unitsDoneIn(course);
    }
    var learned = 0;
    var total = 0;
    var mature = 0;
    var due = 0;
    for (final deck in decks.where((d) => d.lang == lang)) {
      total += deck.cards.length;
      for (final card in deck.cards) {
        final state = progress[deck.keyFor(card)];
        if (state == null) continue;
        learned++;
        if (state.intervalDays >= 21) mature++;
        if (state.isDue(now)) due++;
      }
    }
    return LanguageSummary(
      unitsDone: unitsDone,
      unitsTotal: unitsTotal,
      cardsLearned: learned,
      cardsTotal: total,
      cardsMature: mature,
      cardsDue: due,
    );
  }

  /// The cards forgotten most often, across every deck.
  List<ReviewCard> weakestCards({int limit = 8}) {
    final weak = [
      for (final deck in decks)
        for (final card in deck.cards)
          if ((progress[deck.keyFor(card)]?.lapses ?? 0) > 0) ReviewCard(deck, card),
    ];
    weak.sort((a, b) {
      final sa = progress[a.deck.keyFor(a.card)]!;
      final sb = progress[b.deck.keyFor(b.card)]!;
      final byLapses = sb.lapses.compareTo(sa.lapses);
      return byLapses != 0 ? byLapses : sa.ease.compareTo(sb.ease);
    });
    return weak.take(limit).toList();
  }
}
