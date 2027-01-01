import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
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

    Future<void> choose(String label) async {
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

    await choose('Today and tomorrow');
    expect(find.text('今天上午我看书。'), findsOneWidget);
    await choose('Show pinyin');
    expect(find.text('Jīntiān xiàwǔ wǒ qù xuéxiào.'), findsOneWidget);
    await choose('This morning');
    expect(find.textContaining('Try again.'), findsOneWidget);
    expect(find.text('Next question'), findsNothing);
    await choose('This afternoon');
    await choose('Next question');
    await choose('School');
    expect(find.textContaining('Find 明天'), findsOneWidget);
    await choose('Beijing');
    expect(find.textContaining('去北京 means'), findsOneWidget);
    await choose('Read again');
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Show pinyin'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(app.snapshot().encode(now), before);
  });
}
