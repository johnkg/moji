import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';

import 'package:moji/models/grammar.dart';
import 'package:moji/backup/backup.dart';
import 'test_helpers.dart';

void main() {
  testWidgets('Explore grammar follows the chosen language on a phone', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    Future<void> openLibrary() async {
      final link = find.text('Grammar library');
      await tester.scrollUntilVisible(link, 160,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('8 of 8 patterns'), findsOneWidget);
    }

    Future<void> lookup(String query, String expected) async {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
    }

    await openLibrary();
    expect(find.text('Japanese · Beginner'), findsOneWidget);
    final reading = find.text(beginnerGrammar['ja']!.first.reading);
    expect(reading, findsOneWidget);
    await tester.tap(find.byTooltip('Hide romaji'));
    await tester.pumpAndSettle();
    expect(reading, findsNothing);
    final stored = await app.store.loadStats();
    expect(stored.hiddenGrammarReadings, {'ja'});
    final restored = BackupData.decode(app.snapshot().encode(DateTime.now()));
    expect(restored.stats.earn(5, DateTime.now()).hiddenGrammarReadings, {'ja'});
    await tester.pageBack();
    await tester.pumpAndSettle();
    app.stats = restored.stats;
    await openLibrary();
    expect(find.byTooltip('Show romaji'), findsOneWidget);
    expect(reading, findsNothing);
    await lookup(' KOEN ', '公園で本を読みます。');
    await lookup('umbrella', 'これは姉の傘です。');
    await lookup('你喝茶吗', 'No matches. Try a shorter phrase or a reading without accents.');
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('8 of 8 patterns'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('中文'), -160,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文'));
    await tester.pumpAndSettle();
    await openLibrary();
    expect(find.text('Mandarin · Beginner'), findsOneWidget);
    expect(find.byTooltip('Hide pinyin'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide pinyin'));
    await tester.pumpAndSettle();
    expect(app.stats.hiddenGrammarReadings, {'ja', 'zh'});
    await tester.tap(find.byTooltip('Show pinyin'));
    await tester.pumpAndSettle();
    expect(app.stats.hiddenGrammarReadings, {'ja'});
    await lookup('ni he cha', '你喝茶吗？');
    await lookup('昨天', 'I bought two books yesterday.');
    await lookup('completed action', '了');
    expect(app.stats.lang, 'zh');
    expect(tester.takeException(), isNull);
  });

  test('Each pattern has a searchable example and reading', () {
    for (final points in beginnerGrammar.values) {
      expect(points.map((p) => p.pattern).toSet(), hasLength(points.length));
      for (final p in points) {
        expect(p.example, isNotEmpty);
        expect(p.reading, isNotEmpty);
        expect(p.matches(p.example), isTrue);
        expect(p.matches(p.reading), isTrue);
        expect(p.matches(p.translation), isTrue);
      }
    }
  });
}
