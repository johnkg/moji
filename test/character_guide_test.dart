import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('Explore guide links components and distinguishes written forms', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Character guide'));
    await tester.tap(find.text('Character guide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('木 Tree'));
    await tester.pumpAndSettle();
    expect(find.text('Tree'), findsOneWidget);
    expect(find.text('Grove'), findsOneWidget);
    expect(find.text('Mountain'), findsNothing);
    await tester.scrollUntilVisible(find.text('Rest'), 180,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Radical 人'), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(TextField), -180,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    for (final (term, result) in [
      ('亻', 'Japanese · yasumu'),
      ('体', 'Japanese · karada'),
      ('本', 'Mandarin · tǐ'),
      (' MORI ', 'Mandarin · sēn'),
      ('鱼', 'Different written forms'),
      ('Book', 'Different characters for a similar meaning'),
      ('xyz', 'No matches in this guide'),
    ]) {
      await tester.enterText(find.byType(TextField), term);
      await tester.pumpAndSettle();
      expect(find.text(result), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
