import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/backup/backup.dart';
import 'package:moji/conversations/dialogue.dart';
import 'package:moji/conversations/session.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/services/speaker.dart';
import 'package:moji/speech/speech_check.dart';
import 'package:moji/theme/app_theme.dart';
import 'test_helpers.dart';

class _Voice extends TtsSpeaker {
  _Voice() : super(rate: 1);
  final calls = <(String, String, double)>[];
  @override
  Future<bool> speak(String text, String lang) async {
    calls.add((text, lang, rate));
    return true;
  }

  @override
  Future<void> stop() async {}
}

class _Mic extends UnavailableListener {
  _Mic(this.words);
  final String words;
  @override
  Future<SpeechOutcome> listen(String lang) async => SpeechOutcome.heard([words]);
}

void main() {
  final all = parseDialogues(File('assets/conversations.json').readAsStringSync());
  test('ten paired scenarios, distinct options, complete line notes and 40 distinct branches', () {
    expect(all.map((d) => d.id).toSet(), hasLength(20));
    for (final lang in ['ja', 'zh']) {
      expect(all.where((d) => d.lang == lang), hasLength(10));
    }
    for (final scene in all) {
      expect({scene.prompt.meaning, ...scene.distractors}, hasLength(3));
      expect(scene.branches, hasLength(2));
      expect(scene.branches.map((b) => b.result.text).toSet(), hasLength(2));
      expect(scene.branches.map((b) => b.reply.text).toSet(), hasLength(2));
      for (final line in [
        scene.prompt,
        for (final b in scene.branches) ...[b.reply, b.result]
      ]) {
        for (final field in [line.reading, line.meaning, line.grammar, ...line.parts]) {
          expect(field.trim(), isNotEmpty);
        }
      }
    }
  });
  test('mastery combines separate runs, survives XP and backup, and old saves load', () async {
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker());
    final d = all.first;
    expect(Stats.fromJson({'xp': 10}).dialogues, isEmpty);
    await app.saveDialogue(d, 0, understood: true, spoken: false);
    expect(d.mastered(app.stats.dialogues), isFalse);
    expect(app.snapshot().isEmpty, isFalse);
    await app.saveDialogue(d, 1, understood: false, spoken: true);
    await app.awardXp(1, DateTime.now());
    final stats = BackupData.decode(app.snapshot().encode(DateTime.now())).stats;
    expect(d.mastered(stats.dialogues), isTrue);
    expect(all[1].mastered(stats.dialogues), isFalse);
    expect(stats.dialogues, contains(d.spoken));
  });

  for (final path in ['listen', 'read', 'retry']) {
    testWidgets('complete $path path with accurate credit', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final index = path == 'listen' ? 0 : 1;
      final d = all[index];
      final branch = d.branches[index];
      final voice = _Voice();
      final app = AppState(
          store: MemoryStore(),
          speaker: SilentSpeaker(),
          listener: index == 0 ? _Mic(branch.reply.text) : const UnavailableListener())
        ..dialogues = all;
      await tester.pumpWidget(MaterialApp(
          theme: buildTheme(index == 0 ? Brightness.light : Brightness.dark),
          home: ConversationScreen(app: app, scene: d, voice: voice)));
      Future<void> tap(String label) async {
        final finder = find.text(label).last;
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      if (path == 'read') {
        await tap('Read instead · no listening credit');
      } else {
        await tap('1.0× speed');
        await tap('0.6× speed');
        await tap('Play question');
        expect(voice.calls.single, (d.prompt.text, d.lang, 0.6));
        if (path == 'retry') await tap(d.distractors.first);
      }
      await tap(d.prompt.meaning);
      await tap('Grammar');
      expect(find.text(d.prompt.grammar), findsOneWidget);
      await tap(branch.reply.text);
      await tap('Check my speech');
      await tap('Continue conversation');
      expect(find.text(branch.result.text), findsOneWidget);
      expect(app.stats.dialogues.contains(d.ending(index)), isTrue);
      expect(app.stats.dialogues.contains(d.listening), path == 'listen');
      expect(app.stats.dialogues.contains(d.spoken), index == 0);
    });
  }
}
