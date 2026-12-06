import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/write_screen.dart';
import 'package:moji/writing/strokes.dart';

import 'test_helpers.dart';

// Run from the project root: flutter test

void main() {
  testWidgets('the writing canvas stays put when the "Not quite" hint appears', (tester) async {
    tester.view.physicalSize = const Size(1000, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker());
    app.courses = readAllCourses();
    app.strokes = StrokeData.parse(File('assets/strokes/ja_kana.json').readAsStringSync());
    final course = app.courses.firstWhere((c) => c.id.contains('hiragana'));

    await tester.pumpWidget(MaterialApp(home: WriteScreen(app: app, course: course, unitIndex: 0)));
    await tester.pump();
    await tester.tap(find.text('Trace it'));
    await tester.pump();

    final canvas = find.byType(AspectRatio);
    final before = tester.getTopLeft(canvas);
    expect(find.textContaining('Not quite'), findsNothing);

    // (The test font is very wide, so the view is too, to keep each message short.)
    // Scribble from the bottom right to the top left: wrong place, wrong way.
    final box = tester.getRect(canvas);
    final gesture = await tester.startGesture(box.bottomRight - const Offset(20, 20));
    await gesture.moveTo(box.center);
    await gesture.moveTo(box.topLeft + const Offset(20, 20));
    await gesture.up();
    await tester.pump();

    expect(find.textContaining('Not quite'), findsOneWidget);
    expect(tester.getTopLeft(canvas), before);
    expect(tester.takeException(), isNull);
  });
}
