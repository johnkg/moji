import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
  Future<void> choose(WidgetTester tester, String label) async {
    final target = find.text(label);
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(target, 100,
          scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('Japanese reading is replayable from Explore without saving progress', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    final now = DateTime.utc(2026);
    final before = app.snapshot().encode(now);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('A library visit'), 160,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await choose(tester, 'A library visit');
    expect(find.text('としょかんで ほんを よみます。'), findsOneWidget);
    expect(find.text('Toshokan de hon o yomimasu.'), findsNothing);
    await choose(tester, 'Show romaji');
    expect(find.text('Toshokan de hon o yomimasu.'), findsOneWidget);
    await choose(tester, 'A teacher');
    expect(find.textContaining('before と'), findsOneWidget);
    expect(find.text('Next question'), findsNothing);
    await choose(tester, 'A friend');
    expect(find.textContaining('ともだちと means'), findsOneWidget);
    await choose(tester, 'Next question');
    await choose(tester, 'Read a book');
    expect(find.textContaining('Find いえ'), findsOneWidget);
    await choose(tester, 'Listen to music');
    expect(find.textContaining('いえで means'), findsOneWidget);
    await choose(tester, 'Read again');
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Show romaji'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(app.snapshot().encode(now), before);
  });

  testWidgets('Mandarin reading from Explore supports hints, replay and unchanged progress', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Today and tomorrow'), findsNothing);
    await tester.tap(find.text('中文'));
    await tester.pumpAndSettle();
    final now = DateTime.utc(2026);
    final before = app.snapshot().encode(now);
    final link = find.text('Today and tomorrow');
    await tester.scrollUntilVisible(link, 160, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    await choose(tester, 'Today and tomorrow');
    expect(find.text('今天上午我看书。'), findsOneWidget);
    await choose(tester, 'Show pinyin');
    expect(find.text('Jīntiān xiàwǔ wǒ qù xuéxiào.'), findsOneWidget);
    await choose(tester, 'This morning');
    expect(find.textContaining('Try again.'), findsOneWidget);
    expect(find.text('Next question'), findsNothing);
    await choose(tester, 'This afternoon');
    await choose(tester, 'Next question');
    await choose(tester, 'School');
    expect(find.textContaining('Find 明天'), findsOneWidget);
    await choose(tester, 'Beijing');
    expect(find.textContaining('去北京 means'), findsOneWidget);
    await choose(tester, 'Read again');
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Show pinyin'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(app.snapshot().encode(now), before);
  });
}
