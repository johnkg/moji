import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/models/badges.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/screens/speak_screen.dart';
import 'package:moji/speech/speech_check.dart';

import 'test_helpers.dart';

// Run from the project root: flutter test

/// Hands back scripted outcomes, one per listen, and records what it was asked.
class FakeListener implements SpeechListener {
  FakeListener(this.outcomes, {this.available = true});

  final List<SpeechOutcome> outcomes;
  final bool available;
  final List<String> asked = [];
  int cancels = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<SpeechOutcome> listen(String lang) async {
    asked.add(lang);
    return outcomes.isEmpty ? const SpeechOutcome.problem(SpeechProblem.nothingHeard) : outcomes.removeAt(0);
  }

  @override
  Future<void> cancel() async => cancels++;
}

AppState _app(SpeechListener listener) {
  final app = AppState(store: MemoryStore(), speaker: SilentSpeaker(), listener: listener);
  app.courses = readAllCourses();
  app.decks = readAllDecks();
  return app;
}

Future<void> _open(WidgetTester tester, AppState app, {String course = 'ja_speaking_course', int unit = 0}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final c = app.courses.firstWhere((c) => c.id == course);
  await tester.pumpWidget(MaterialApp(home: SpeakScreen(app: app, course: c, unitIndex: unit)));
  await tester.pump();
}

void main() {
  group('scoring', () {
    test('ignores case, spaces and punctuation, and writes katakana as hiragana for Japanese', () {
      expect(normalizeSpoken('Hello,  World!', 'zh'), 'helloworld');
      expect(normalizeSpoken('コーヒー、ください。', 'ja'), 'こーひーください');
      expect(normalizeSpoken('コーヒー', 'zh'), 'コーヒー', reason: 'only Japanese folds katakana');
    });

    test('similarity runs from 0 to 1', () {
      expect(similarity('abc', 'abc'), 1);
      expect(similarity('abc', ''), 0);
      expect(similarity('abcd', 'abcf'), 0.75);
      expect(similarity('', ''), 1);
    });

    test('a right phrase is good, a near one is close, a wrong one is a miss', () {
      expect(scoreSpeech('こんにちは', ['こんにちは'], 'ja').verdict, Verdict.good);
      expect(scoreSpeech('こんにちは', ['こんにちは。'], 'ja').verdict, Verdict.good);
      expect(scoreSpeech('こんにちは', ['こんにちわ'], 'ja').verdict, Verdict.good, reason: 'one sound off in five');
      expect(scoreSpeech('こんにちは', ['こんばんは'], 'ja').verdict, Verdict.close);
      expect(scoreSpeech('こんにちは', ['ありがとう'], 'ja').verdict, Verdict.miss);
    });

    test('the best of the recogniser\'s guesses counts', () {
      final score = scoreSpeech('ありがとう', ['あり合う', 'ありがとう', 'ありがと'], 'ja');
      expect(score.verdict, Verdict.good);
      expect(score.heard, 'ありがとう');
    });

    test('Mandarin is compared as written characters', () {
      expect(scoreSpeech('你好', ['你好。'], 'zh').verdict, Verdict.good);
      expect(scoreSpeech('谢谢', ['谢谢你'], 'zh').verdict, Verdict.close);
      expect(scoreSpeech('你好', ['再见'], 'zh').verdict, Verdict.miss);
    });

    test('hearing nothing scores zero', () {
      expect(scoreSpeech('你好', const [], 'zh').similarity, 0);
    });
  });

  group('counting', () {
    test('phrases said aloud are counted and earn badges', () {
      var s = const Stats();
      for (var i = 0; i < 10; i++) {
        s = s.earn(3, DateTime(2026, 3, 9, 9), spoken: 1);
      }
      expect(s.spoken, 10);
      expect(Stats.fromJson(s.toJson()).spoken, 10);
      final ctx = BadgeContext(stats: s, completedUnits: const {}, courses: const []);
      final earned = buildBadges(const []).where((b) => b.earned(ctx)).map((b) => b.id).toSet();
      expect(earned, contains('spoken_10'));
      expect(earned, isNot(contains('spoken_50')));
      expect(const Stats().spoken, 0);
      expect(Stats.fromJson({'xp': 5}).spoken, 0);
    });
  });

  group('speak screen', () {
    testWidgets('a phrase said right earns XP once, and the unit finishes with the total', (tester) async {
      final app = _app(FakeListener([
        const SpeechOutcome.heard(['こんにちは']),
        const SpeechOutcome.heard(['おはよう']),
        const SpeechOutcome.heard(['こんばんは']),
        const SpeechOutcome.heard(['さようなら']),
      ]));
      await _open(tester, app);
      expect(find.text('konnichiwa'), findsOneWidget);
      expect(find.text('Say it'), findsOneWidget);

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Say it'));
        await tester.pumpAndSettle();
        expect(find.text('Yes, that sounds right.'), findsOneWidget);
        expect(find.text('+3 XP'), findsOneWidget);
        await tester.tap(find.text(i == 3 ? 'Finish' : 'Next'));
        await tester.pump();
      }
      expect(find.text('Speaking practice done'), findsOneWidget);
      expect(find.text('+12 XP'), findsOneWidget);
      expect(find.textContaining('4 of 4'), findsOneWidget);
      expect(app.stats.spoken, 4);
      expect(app.stats.xp, 12);
    });

    testWidgets('a wrong try gives no XP, can be retried, and the same phrase never pays twice', (tester) async {
      final listener = FakeListener([
        const SpeechOutcome.heard(['ありがとう']), // miss
        const SpeechOutcome.heard(['こんにちは']), // right
      ]);
      final app = _app(listener);
      await _open(tester, app);
      await tester.tap(find.text('Say it'));
      await tester.pumpAndSettle();
      expect(find.textContaining('not quite it'), findsOneWidget);
      expect(find.textContaining('I heard'), findsOneWidget);
      expect(app.stats.xp, 0);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Yes, that sounds right.'), findsOneWidget);
      expect(app.stats.xp, 3);
      expect(listener.asked, ['ja', 'ja']);
    });

    testWidgets('can skip a phrase that will not be understood', (tester) async {
      final app = _app(FakeListener([const SpeechOutcome.problem(SpeechProblem.nothingHeard)]));
      await _open(tester, app);
      await tester.tap(find.text('Say it'));
      await tester.pumpAndSettle();
      expect(find.textContaining('did not hear anything'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(find.text('ohayou'), findsOneWidget);
      expect(app.stats.xp, 0);
    });

    testWidgets('says so when the microphone is refused', (tester) async {
      final app = _app(FakeListener([const SpeechOutcome.problem(SpeechProblem.permissionDenied)]));
      await _open(tester, app);
      await tester.tap(find.text('Say it'));
      await tester.pumpAndSettle();
      expect(find.textContaining('microphone is turned off'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('where nothing can listen it still works as repeat-after-me, with no XP', (tester) async {
      final app = _app(FakeListener(const [], available: false));
      await _open(tester, app);
      expect(find.text('Say it'), findsNothing);
      expect(find.textContaining('cannot listen'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Next'));
        await tester.pump();
      }
      await tester.tap(find.text('Finish'));
      await tester.pump();
      expect(find.text('Speaking practice done'), findsOneWidget);
      expect(find.text('You said 4 phrases aloud.'), findsOneWidget);
      expect(app.stats.xp, 0);
    });

    testWidgets('Mandarin units listen for Mandarin', (tester) async {
      final listener = FakeListener([const SpeechOutcome.heard(['你好'])]);
      final app = _app(listener);
      await _open(tester, app, course: 'zh_speaking_course');
      await tester.tap(find.text('Say it'));
      await tester.pumpAndSettle();
      expect(listener.asked, ['zh']);
      expect(find.text('Yes, that sounds right.'), findsOneWidget);
    });
  });

  testWidgets('Speak units have a microphone button, and reading units do not', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final app = _app(FakeListener(const []));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
    await tester.pump();
    expect(find.byTooltip('Say these aloud'), findsOneWidget, reason: 'only the first, open unit of the open course');
    expect(find.byIcon(Icons.mic), findsOneWidget);
  });
}
