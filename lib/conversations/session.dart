import 'package:flutter/material.dart';
import '../app_state.dart';
import '../screens/locales.dart';
import '../services/speaker.dart';
import '../speech/speech_check.dart';
import 'dialogue.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.app, required this.scene, this.voice});
  final AppState app;
  final Dialogue scene;
  final TtsSpeaker? voice;

  @override
  State<ConversationScreen> createState() => _ConversationState();
}

enum _Stage { listen, reply, shadow, finish }

class _ConversationState extends State<ConversationScreen> {
  Dialogue get scene => widget.scene;
  late final voice = widget.voice ?? TtsSpeaker(rate: 1, requireVoice: true);
  late final answers = _answers();
  _Stage stage = _Stage.listen;
  int branch = 0;
  bool played = false,
      transcript = false,
      wrong = false,
      understood = false,
      recording = false,
      spoken = false,
      saving = false;
  String? feedback;
  int attempt = 0;
  Branch get choice => scene.branches[branch];

  List<String> _answers() => [scene.prompt.meaning, ...scene.distractors]..shuffle();

  @override
  void dispose() {
    voice.stop();
    widget.app.listener.cancel();
    super.dispose();
  }

  Future<void> play(String text) async {
    if (recording) return;
    final ok = await voice.speak(text, scene.lang);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Voice unavailable. You can read the dialogue instead.')));
    }
    if (stage == _Stage.listen && ok) setState(() => played = true);
  }

  Future<void> shadow() async {
    final token = ++attempt;
    setState(() {
      recording = true;
      feedback = null;
    });
    await voice.stop();
    if (!mounted || token != attempt) return;
    final result = await widget.app.listener.listen(scene.lang);
    if (!mounted || token != attempt) return;
    final score = result.ok ? scoreSpeech(choice.reply.text, result.heard, scene.lang) : null;
    setState(() {
      recording = false;
      if (score != null) {
        spoken = spoken || score.verdict == Verdict.good;
        feedback = score.verdict == Verdict.good
            ? 'Matched! Heard “${score.heard}”'
            : 'Heard “${score.heard}”. Listen slowly and try again.';
      } else {
        feedback = result.problem == SpeechProblem.nothingHeard
            ? 'No speech detected. Try again or continue.'
            : 'Microphone unavailable. Repeat aloud and continue.';
      }
    });
  }

  Future<void> finish() async {
    if (saving || recording) return;
    setState(() => saving = true);
    try {
      await widget.app.saveDialogue(scene, branch, understood: understood, spoken: spoken);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to save. Please try again.')));
      return;
    }
    if (mounted)
      setState(() {
        stage = _Stage.finish;
        saving = false;
      });
  }

  Widget sentence(Line line, {bool mine = false}) {
    final theme = Theme.of(context);
    return Card(
        color: mine ? theme.colorScheme.secondaryContainer : null,
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(line.text, locale: scriptLocale(scene.lang), style: theme.textTheme.titleLarge)),
                IconButton(
                    tooltip: 'Play line',
                    onPressed: recording ? null : () => play(line.text),
                    icon: const Icon(Icons.volume_up_rounded)),
              ]),
              Text(line.reading, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(line.meaning, style: theme.textTheme.titleMedium),
              ExpansionTile(
                  key: ValueKey(line.text),
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Grammar'),
                  children: [
                    Wrap(spacing: 6, children: [
                      for (final part in line.parts)
                        ActionChip(
                            label: Text(part, locale: scriptLocale(scene.lang)),
                            onPressed: recording ? null : () => play(part))
                    ]),
                    const SizedBox(height: 10),
                    Text(line.grammar),
                  ]),
            ])));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saved = widget.app.stats.dialogues;
    final title =
        ['Listen for meaning', 'Choose your reply', 'Shadow your reply', 'Conversation complete'][stage.index];
    return Scaffold(
        appBar: AppBar(title: Text(scene.title)),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 660),
                    child: ListView(
                        key: ValueKey(stage),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        children: [
                          LinearProgressIndicator(value: (stage.index + 1) / 4),
                          const SizedBox(height: 18),
                          Text(title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(scene.name,
                                    locale: scriptLocale(scene.lang), style: theme.textTheme.titleLarge),
                                DropdownButton<double>(
                                    value: voice.rate,
                                    items: [
                                      for (final speed in [0.6, 0.8, 1.0, 1.2])
                                        DropdownMenuItem(value: speed, child: Text('$speed× speed'))
                                    ],
                                    onChanged: recording ? null : (v) => setState(() => voice.rate = v!)),
                              ]),
                          if (stage == _Stage.listen) ...[
                            if (!transcript)
                              Card(
                                  color: theme.colorScheme.primaryContainer,
                                  child: Padding(
                                      padding: const EdgeInsets.all(22),
                                      child: Column(children: [
                                        Icon(Icons.graphic_eq_rounded,
                                            size: 56, color: theme.colorScheme.onPrimaryContainer),
                                        Text('Listen to the opening question. Choose its meaning in English.',
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                                      ]))),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                                onPressed: () => play(scene.prompt.text),
                                icon: const Icon(Icons.volume_up_rounded),
                                label: Text(played ? 'Replay question' : 'Play question')),
                            if (!transcript)
                              TextButton(
                                  onPressed: () => setState(() => transcript = true),
                                  child: const Text('Read instead · no listening credit')),
                            if (transcript) sentence(scene.prompt),
                            if (played || transcript) ...[
                              const SizedBox(height: 14),
                              const Text('What did they ask?'),
                              for (final answer in answers)
                                OutlinedButton(
                                    onPressed: () {
                                      if (answer != scene.prompt.meaning) {
                                        setState(() => wrong = true);
                                        return;
                                      }
                                      setState(() {
                                        understood = played && !transcript && !wrong;
                                        stage = _Stage.reply;
                                      });
                                    },
                                    child: Text(answer, textAlign: TextAlign.center)),
                              if (wrong)
                                const Text('Try again. Replay the question or read the transcript for help.'),
                            ]
                          ],
                          if (stage == _Stage.reply) ...[
                            sentence(scene.prompt),
                            const SizedBox(height: 14),
                            const Text('Both replies work. Each leads to a different ending.'),
                            for (final (i, b) in scene.branches.indexed)
                              Card(
                                  child: ListTile(
                                      title: Text(b.reply.text, locale: scriptLocale(scene.lang)),
                                      subtitle: Text(b.reply.meaning),
                                      trailing: Icon(saved.contains(scene.ending(i))
                                          ? Icons.check_circle_outline
                                          : Icons.chevron_right),
                                      onTap: () => setState(() {
                                            branch = i;
                                            stage = _Stage.shadow;
                                          }))),
                          ],
                          if (stage == _Stage.shadow) ...[
                            const Text(
                                'Listen, then repeat with the same rhythm. Use the microphone to check the words or practise on your own.'),
                            sentence(choice.reply, mine: true),
                            FilledButton.icon(
                                onPressed: saving
                                    ? null
                                    : recording
                                        ? () {
                                            attempt++;
                                            widget.app.listener.cancel();
                                            setState(() => recording = false);
                                          }
                                        : shadow,
                                icon: Icon(recording ? Icons.stop : Icons.mic),
                                label: Text(recording ? 'Stop listening' : 'Check my speech')),
                            if (feedback != null) Text(feedback!, textAlign: TextAlign.center),
                            OutlinedButton(
                                onPressed: recording || saving ? null : finish,
                                child: const Text('Continue conversation')),
                          ],
                          if (stage == _Stage.finish) ...[
                            Text(scene.mastered(saved)
                                ? 'Mastered ✓'
                                : '${scene.endings(saved)}/2 endings · ${saved.contains(scene.listening) ? "Listening passed" : "Try listening again"}'),
                            sentence(choice.result),
                            FilledButton(
                                onPressed: () => Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute<void>(
                                        builder: (_) => ConversationScreen(app: widget.app, scene: scene))),
                                child: const Text('Play again')),
                            TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Back to conversations')),
                          ]
                        ])))));
  }
}
