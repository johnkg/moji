import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/models/component_prompt.dart';
import 'package:moji/models/custom_deck.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
  test('Each question has one documented answer in the selected deck', () {
    for (final entry in componentPrompts.entries) {
      final deck = readAllDecks().singleWhere((d) =>
          d.id == (entry.key == 'ja' ? 'ja_kanji' : 'zh_hanzi'));
      final forms = deck.cards.map((card) => card.front).toSet();
      expect(entry.value, hasLength(5));
      for (final prompt in entry.value) {
        expect(forms, contains(prompt.form));
        if (!prompt.reverse) expect(forms, containsAll(prompt.choices));
        expect(prompt.choices.toSet(), hasLength(3));
        expect(prompt.choices.where((c) => prompt.matches(c, entry.key)),
            [prompt.answer], reason: prompt.question);
        expect(prompt.parts.note, isNotEmpty);
      }
    }
    expect(componentPrompts['ja']!.last.answer, '八');
    expect(componentPrompts['zh']!.last.answer, '亠');
  });

  test('Transfer moves a known part to a different documented deck form', () {
    for (final lang in ['ja', 'zh']) {
      final practice = componentPrompts[lang]!;
      final challenge = transferPrompts[lang]!;
      final forms = readAllDecks().singleWhere((d) =>
          d.id == (lang == 'ja' ? 'ja_kanji' : 'zh_hanzi')).cards.map((c) => c.front);
      expect(challenge, hasLength(2));
      expect(challenge.first.cue, practice.first.form);
      expect(challenge.first.answer, practice.first.cue);
      expect(challenge.last.cue, challenge.first.answer);
      expect(practice.map((p) => p.form), isNot(contains(challenge.last.form)));
      expect(challenge.last.parts.radical, lang == 'ja' ? '木' : '日');
      for (final prompt in challenge) {
        expect(forms, contains(prompt.cue));
        expect(forms, containsAll(prompt.choices));
        expect(prompt.choices.toSet(), hasLength(3));
        expect(prompt.choices.where((option) => prompt.matches(option, lang)),
            [prompt.answer], reason: prompt.question);
      }
    }
  });

  for (final size in [const Size(360, 740), const Size(1280, 850)]) {
    for (final lang in ['ja', 'zh']) {
      testWidgets('Explore parts practice $lang at $size preserves learner data', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final key = lang == 'ja' ? 'ja_kanji:1' : 'zh_hanzi:1';
        final store = MemoryStore()
          ..stats = Stats(lang: lang, xp: 48, bookmarks: {key}, hiddenGrammarReadings: {lang},
              customDecks: [CustomDeck(lang, 'Trip', [key])]);
        final app = AppState(store: store, speaker: SilentSpeaker())
          ..courses = readAllCourses()
          ..decks = readAllDecks()
          ..stats = store.stats;
        final now = DateTime(2026, 1, 1);
        final before = app.snapshot().encode(now);
        await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));

        Future<void> tap(String label) async {
          final target = find.text(label);
          if (target.hitTestable().evaluate().isEmpty) {
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
          }
          await tester.tap(target.hitTestable());
          await tester.pumpAndSettle();
        }

        Future<void> choose(String value) async {
          final target = find.widgetWithText(OutlinedButton, value);
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
          expect(tester.widget<OutlinedButton>(target).onPressed, isNull);
        }

        await tap('Explore');
        await tap('Character guide');
        await tap('Practice parts');
        final questions = componentPrompts[lang]!;
        for (final (i, question) in questions.indexed) {
          expect(find.text(question.question), findsOneWidget);
          expect(find.text(question.parts.note), findsNothing);
          if (i == 0) {
            await choose(question.choices.firstWhere((c) => c != question.answer));
            expect(find.textContaining('Answer · ${question.answer}'), findsOneWidget);
          } else {
            await choose(question.answer);
            expect(find.text('Correct · ${question.answer}'), findsOneWidget);
          }
          expect(find.text(question.parts.note), findsOneWidget);
          await tap(i == 4 ? 'See results' : 'Next');
        }
        expect(find.text('4 of 5 correct'), findsOneWidget);
        await tap('Retry missed');
        expect(find.text(questions.first.question), findsOneWidget);
        await choose(questions.first.answer);
        await tap('See results');
        expect(find.text('1 of 1 correct'), findsOneWidget);
        await tap('Try a new shape');
        final challenge = transferPrompts[lang]!;
        final target = challenge.last;
        expect(find.text(challenge.first.question), findsOneWidget);
        await choose(challenge.first.answer);
        await tap('Next');
        expect(find.text(target.question), findsOneWidget);
        expect(find.text(target.parts.note), findsNothing);
        await choose(target.choices.firstWhere((c) => c != target.answer));
        expect(find.text(target.parts.note), findsOneWidget);
        expect(find.textContaining(lang == 'ja'
            ? 'Jitenon lists 来 under 木' : 'Hàndiǎn lists 是 under 日'), findsOneWidget);
        await tap('See results');
        expect(find.text('1 of 2 correct'), findsOneWidget);
        await tap('Retry missed');
        expect(find.text(target.question), findsOneWidget);
        await choose(target.answer);
        expect(find.text('Correct · ${target.answer}'), findsOneWidget);
        await tap('See results');
        expect(find.text('1 of 1 correct'), findsOneWidget);
        await tap('Replay challenge');
        expect(find.text(challenge.first.question), findsOneWidget);
        await choose(challenge.first.answer);
        await tap('Next');
        await choose(target.answer);
        await tap('See results');
        expect(find.text('2 of 2 correct'), findsOneWidget);
        await tap('Practice again');
        expect(find.text('1 of 5 · Visible part'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Practice parts'), findsOneWidget);
        expect(app.snapshot().encode(now), before);
        expect(store.stats.toJson(), app.stats.toJson());
        expect(tester.takeException(), isNull);
      });
    }
  }
}
