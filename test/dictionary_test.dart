import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('Explore dictionary searches only the selected language on a phone', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    for (final term in ['一', ' ICHI ', 'one']) {
      await tester.enterText(find.byType(TextField), term);
      await tester.pumpAndSettle();
      expect(find.text('ichi · one · First kanji'), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), '你好');
    await tester.pumpAndSettle();
    expect(find.text('No matches in these decks'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Search your decks'), findsOneWidget);
  });
}
