import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moji/app_state.dart';
import 'package:moji/backup/backup.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/services/progress_store.dart';

import 'test_helpers.dart';

class _FailingStore extends MemoryStore {
  @override
  Future<void> saveStats(Stats value) async => throw StateError('Unavailable');
}

void main() {
  test('Old stats, bookmark-only backup and failed writes', () async {
    final old = Stats.fromJson({'xp': 17});
    expect(old.bookmarks, isEmpty);
    final app = AppState(store: _FailingStore(), speaker: SilentSpeaker())
      ..stats = old;
    final deck = readAllDecks().first;
    await expectLater(app.toggleBookmark(deck, deck.cards.first), throwsStateError);
    expect(app.stats.toJson(), old.toJson());
    app.stats = const Stats(bookmarks: {'a:b'});
    expect(app.snapshot().isEmpty, isFalse);
    expect(BackupData.decode(app.snapshot().encode(DateTime.now())).stats.bookmarks, {'a:b'});
    expect(app.stats.earn(5, DateTime.now()).bookmarks, {'a:b'});
  });

  for (final size in [const Size(360, 740), const Size(1280, 850)]) {
    testWidgets('Explore saved cards persist and respect language at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = SharedPrefsProgressStore();
      await store.saveStats(const Stats(xp: 17));
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<AppState> launch() async {
        final app = AppState(store: SharedPrefsProgressStore(), speaker: SilentSpeaker())
          ..courses = readAllCourses()
          ..decks = readAllDecks();
        app.stats = await app.store.loadStats();
        await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
        await tap(find.text('Explore'));
        await tap(find.text('Dictionary'));
        return app;
      }

      final first = await launch();
      await tester.enterText(find.byType(TextField), 'ichi');
      await tester.pumpAndSettle();
      final kanji = find.widgetWithText(ListTile, 'ichi · one · First kanji');
      await tap(find.descendant(of: kanji, matching: find.byTooltip('Save card')));
      final deck = first.decks.firstWhere((d) => d.title == 'First kanji');
      expect(first.stats.bookmarks, {deck.keyFor(deck.cards.firstWhere((c) => c.front == '一'))});
      await tap(find.byTooltip('Save card').first);
      expect(first.stats.bookmarks, {'ja_kanji:1', 'ja_words:1'});
      await tester.pumpWidget(const SizedBox.shrink());
      final app = await launch();
      await tap(find.text('Saved'));
      expect(find.text('ichi · one · First kanji'), findsOneWidget);
      await tap(find.text('Review saved (2)'));
      await tap(find.text('Reveal'));
      await tap(find.text('Next'));
      await tap(find.text('Reveal'));
      expect(find.descendant(of: find.byType(AlertDialog), matching: find.text('ichi')), findsOneWidget);
      await tap(find.text('Finish'));
      expect(app.stats.xp, 17);
      expect(app.progress, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.text('中文'));
      await tap(find.text('Dictionary'));
      await tap(find.text('Saved'));
      expect(find.text('No saved cards in this language'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.text('日本語'));
      await tap(find.text('Dictionary'));
      await tap(find.text('Saved'));
      await tap(find.descendant(of: kanji, matching: find.byTooltip('Remove bookmark')));
      expect((await store.loadStats()).bookmarks, {'ja_words:1'});
      await tap(find.byTooltip('Remove bookmark'));
      expect(find.text('No saved cards in this language'), findsOneWidget);
      expect((await store.loadStats()).bookmarks, isEmpty);
      expect((await store.loadStats()).xp, 17);
      expect(tester.takeException(), isNull);
    });
  }
}
