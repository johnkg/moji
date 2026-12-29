import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/character_index.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
  test('Index preserves every source card and excludes non-character decks', () {
    final decks = readAllDecks();
    final index = characterIndex(decks, 'zh');
    expect(index, hasLength(126));
    expect(index.values.where((cards) => cards.length == 2), hasLength(29));
    expect(index['本']!.keys.first, 'zh');
    expect(index.values.expand((cards) => cards.values), hasLength(155));
    for (final deck in decks.where((d) => ['ja_kanji', 'zh_hanzi'].contains(d.id))) {
      for (final card in deck.cards) {
        expect(index[card.front]![deck.lang], same(card));
      }
    }
  });

  for (final size in [const Size(360, 740), const Size(1280, 850)]) {
    testWidgets('Explore character index filters and compares at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
        ..courses = readAllCourses()
        ..decks = readAllDecks();
      final before = app.stats.toJson();
      await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
      Future<void> tap(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      Future<void> query(String value) async {
        await tester.enterText(find.byType(TextField), value);
        await tester.pumpAndSettle();
      }

      await tap('Explore');
      await tap('Character guide');
      await tap('Index');
      expect(find.text('Matching forms: 126'), findsOneWidget);
      await tap('Kanji');
      expect(find.text('Matching forms: 60'), findsOneWidget);
      await tap('Hanzi');
      expect(find.text('Matching forms: 95'), findsOneWidget);
      await tap('Both');
      expect(find.text('Matching forms: 29'), findsOneWidget);
      await query('本');
      expect(find.text('Japanese · hon'), findsOneWidget);
      expect(find.text('Mandarin · běn'), findsOneWidget);
      expect(find.text('book, origin'), findsOneWidget);
      expect(find.text('(for books), root'), findsOneWidget);
      await query(' XUE ');
      expect(find.text('Japanese · gaku'), findsOneWidget);
      await query('車');
      expect(find.text('Matching forms: 0'), findsOneWidget);
      await tap('Kanji');
      expect(find.text('Japanese · kuruma'), findsOneWidget);
      await query('vehicle');
      expect(find.text('Japanese · kuruma'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Matching forms: 60'), findsOneWidget);
      expect(app.stats.toJson(), before);
      expect(tester.takeException(), isNull);
    });
  }
}
