import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/backup/backup.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/screens/focus_screen.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/screens/mastery_screen.dart';
import 'package:moji/srs/scheduler.dart';
import 'package:moji/theme/app_theme.dart';
import 'test_helpers.dart';

AppState fixture() => AppState(store: MemoryStore(), speaker: SilentSpeaker())
  ..courses = readAllCourses()
  ..decks = readAllDecks();

void main() {
  final now = DateTime(2026, 12, 31, 23, 59);
  final later = now.add(const Duration(minutes: 2));
  test('bonus is shared across languages, survives backups and resets at midnight', () async {
    final app = fixture();
    final c = app.courses.first;
    expect(await app.claimBonus(now), isFalse);
    await app.completeUnit(c, c.units.first, now);
    await app.setLanguage('zh');
    await app.awardXp(5, now, written: 1);
    final xp = app.stats.xp;
    expect(await Future.wait([app.claimBonus(now), app.claimBonus(now)]), [true, false]);
    expect(app.stats.xp, xp + 10);
    final saved = BackupData.decode(app.snapshot().encode(now)).stats;
    expect(saved.questsAt(now).claimed, isTrue);
    expect(saved.questsAt(later).completed, 0);
    expect(await app.claimBonus(later), isFalse);
    await app.awardXp(3, later, spoken: 1);
    expect(app.stats.quests.completed, 1);
    expect(app.stats.quests.claimed, isFalse);
    expect(Stats.fromJson({'xp': 45}).mistakes, isEmpty);
  });

  test('missed items have priority, successful recall lowers priority without rescheduling', () async {
    final app = fixture();
    final c = app.courses.first;
    final unit = c.units.first;
    final key = unit.items.first.card!;
    await app.completeUnit(c, unit, now, missedCards: {key, unit.items.last.card!});
    final item = app.focusCards('ja', now).firstWhere((e) => e.deck.keyFor(e.card) == key);
    final before = app.progress[key];
    await app.recordRecall(item, false, now);
    expect(app.focusCards('ja', now).first.card, item.card);
    expect(app.focusCards('zh', now), isEmpty);
    expect(BackupData.decode(app.snapshot().encode(now)).stats.mistakes[key], 2);
    await app.recordRecall(item, true, now);
    await app.recordRecall(item, true, now);
    expect(app.stats.mistakes.containsKey(key), isFalse);
    expect(app.progress[key], same(before));
    await app.grade(item.deck, item.card, Grade.again, now);
    expect(app.stats.quests.recalls, 2);
    expect(app.stats.mistakes[key], 1);
    await app.grade(item.deck, item.card, Grade.good, now);
    expect(app.stats.quests.ready, isTrue);
    expect(app.stats.mistakes.containsKey(key), isFalse);
  });

  test('mastery requires three weeks between reviews and no unresolved misses', () {
    final card = CardState(reps: 5, lapses: 1, ease: 2.4, intervalDays: 21, dueMs: later.millisecondsSinceEpoch);
    expect(Mastery.of(null, 0, now), Mastery.unseen);
    expect(Mastery.of(card, 0, now), Mastery.retained);
    expect(Mastery.of(card, 1, now), Mastery.revisit);
    expect(Mastery.of(card, 0, later), Mastery.revisit);
  });

  testWidgets('daily mission opens and awards once on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 730);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = fixture();
    final c = app.courses.first;
    await app.completeUnit(c, c.units.first, DateTime.now());
    await app.awardXp(5, DateTime.now(), spoken: 1);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.pumpAndSettle();
    for (final label in ['Daily missions · 2/3', 'Claim +10 XP', 'Done']) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(app.stats.quests.claimed, isTrue);
    expect(find.text('Claim +10 XP'), findsNothing);
  });

  testWidgets('mistake practice clears a recovered kana and mastery shows its reading', (tester) async {
    final app = fixture();
    final deck = app.decks.firstWhere((d) => d.id == 'ja_hiragana');
    await app.grade(deck, deck.cards.first, Grade.again, DateTime.now());
    await tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.dark), home: HomeScreen(app: app)));
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Practice');
    await tap('Mistake practice');
    expect(find.byType(FocusScreen), findsOneWidget);
    await tap('a');
    await tap('See results');
    await tap('Done');
    expect(find.text('Mistake practice'), findsNothing);
    await tap('Character mastery');
    await tap('あ');
    expect(find.textContaining('a ·'), findsOneWidget);
  });
}
