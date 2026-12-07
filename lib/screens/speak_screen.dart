import '../theme/app_theme.dart';
import '../widgets/title_text.dart';
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/badges.dart';
import '../models/course.dart';
import '../speech/speech_check.dart';
import '../widgets/rewards.dart';
import 'locales.dart';

enum _Phase { ready, listening, result }

/// Say each phrase of a unit aloud. Listen to the recording, say it, and see
/// whether it was understood. Never a dead end: a phrase can always be skipped.
class SpeakScreen extends StatefulWidget {
  const SpeakScreen({super.key, required this.app, required this.course, required this.unitIndex});

  final AppState app;
  final Course course;
  final int unitIndex;

  @override
  State<SpeakScreen> createState() => _SpeakScreenState();
}

class _SpeakScreenState extends State<SpeakScreen> {
  late final LessonUnit _unit = widget.course.units[widget.unitIndex];

  int _index = 0;
  _Phase _phase = _Phase.ready;
  SpeechOutcome? _outcome;
  SpeechScore? _score;

  /// Phrases already said well, so a repeat never pays twice.
  final Set<int> _said = {};
  int _earned = 0;
  bool _goalMet = false;
  bool _allDone = false;
  bool? _available;
  final List<BadgeDef> _badges = [];

  LessonItem get _item => _unit.items[_index];
  String get _lang => widget.course.lang;
  bool get _good => _score?.verdict == Verdict.good;

  @override
  void initState() {
    super.initState();
    widget.app.listener.isAvailable().then((ok) {
      if (mounted) setState(() => _available = ok);
    });
  }

  @override
  void dispose() {
    widget.app.listener.cancel();
    super.dispose();
  }

  void _listen() {
    widget.app.speaker.speak(_item.front, _lang);
  }

  Future<void> _say() async {
    setState(() {
      _phase = _Phase.listening;
      _outcome = null;
      _score = null;
    });
    final index = _index;
    final outcome = await widget.app.listener.listen(_lang);
    if (!mounted || index != _index || _phase != _Phase.listening) return;
    final score = outcome.ok ? scoreSpeech(_item.front, outcome.heard, _lang) : null;
    setState(() {
      _phase = _Phase.result;
      _outcome = outcome;
      _score = score;
      if (outcome.problem == SpeechProblem.unavailable) _available = false;
    });
    if (score?.verdict == Verdict.good && _said.add(index)) await _award();
  }

  Future<void> _stop() async {
    await widget.app.listener.cancel();
    if (!mounted) return;
    setState(() => _phase = _Phase.ready);
  }

  Future<void> _award() async {
    await widget.app.awardXp(AppState.speakXp, DateTime.now(), spoken: 1);
    if (!mounted) return;
    setState(() {
      _earned += AppState.speakXp;
      _goalMet = _goalMet || widget.app.takeGoalMet();
      _badges.addAll(widget.app.takeNewBadges());
    });
  }

  void _next() {
    if (_index + 1 >= _unit.items.length) {
      setState(() => _allDone = true);
      return;
    }
    setState(() {
      _index++;
      _phase = _Phase.ready;
      _outcome = null;
      _score = null;
    });
  }

  String _message() {
    final problem = _outcome?.problem;
    switch (problem) {
      case SpeechProblem.unavailable:
        return 'This browser cannot listen. Chrome and Edge can. You can still play the recording and say it aloud.';
      case SpeechProblem.permissionDenied:
        return 'The microphone is turned off. Allow it for this site in the browser, then try again.';
      case SpeechProblem.nothingHeard:
        return 'I did not hear anything. Check the microphone and try again.';
      case SpeechProblem.failed:
        return 'Something went wrong with listening. Try again.';
      case null:
        break;
    }
    switch (_score?.verdict) {
      case Verdict.good:
        return 'Yes, that sounds right.';
      case Verdict.close:
        return 'Close. Listen once more and try again.';
      case Verdict.miss:
      case null:
        return 'That was not quite it. Listen once more and try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_allDone) return _buildFinished(theme);
    final total = _unit.items.length;
    final canListen = _available != false;
    return Scaffold(
      appBar: AppBar(title: TitleText('Say it: ${_unit.title}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              LinearProgressIndicator(value: _index / total),
              const SizedBox(height: 16),
              Text('Say it aloud', style: theme.textTheme.titleMedium),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Text(_item.reading, textAlign: TextAlign.center, style: theme.textTheme.displaySmall),
                      const SizedBox(height: 8),
                      Text(
                        _item.front,
                        locale: scriptLocale(_lang),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(_item.meaning, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _listen,
                        icon: const Icon(Icons.volume_up),
                        label: const Text('Listen'),
                      ),
                      const SizedBox(height: 24),
                      _status(theme),
                    ],
                  ),
                ),
              ),
              _actions(canListen),
            ],
          ),
        ),
      ),
    );
  }

  Widget _status(ThemeData theme) {
    switch (_phase) {
      case _Phase.ready:
        if (_available == false) {
          return Text(
            'This browser cannot listen. Chrome and Edge can. You can still play the recording and say it aloud.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          );
        }
        return Text('Tap the microphone, then say it.', style: theme.textTheme.bodyMedium);
      case _Phase.listening:
        return Column(
          children: [
            const SizedBox(height: 28, width: 28, child: CircularProgressIndicator(strokeWidth: 3)),
            const SizedBox(height: 12),
            Text('Listening. Say it now.', style: theme.textTheme.bodyLarge),
          ],
        );
      case _Phase.result:
        final heard = _score?.heard ?? '';
        final color = _good ? successColor(context) : theme.colorScheme.onSurface;
        return Column(
          children: [
            if (heard.isNotEmpty)
              Text('I heard: $heard', locale: scriptLocale(_lang), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              _message(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
            if (_good && _said.contains(_index) && _earned > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('+${AppState.speakXp} XP', style: theme.textTheme.bodyMedium),
              ),
          ],
        );
    }
  }

  Widget _actions(bool canListen) {
    final isLast = _index + 1 >= _unit.items.length;
    switch (_phase) {
      case _Phase.listening:
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton(onPressed: _stop, child: const Text('Cancel')),
        );
      case _Phase.ready:
        return Column(
          children: [
            if (canListen)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(onPressed: _say, icon: const Icon(Icons.mic), label: const Text('Say it')),
              ),
            TextButton(onPressed: _next, child: Text(canListen ? 'Skip' : (isLast ? 'Finish' : 'Next'))),
          ],
        );
      case _Phase.result:
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: _good
                  ? FilledButton(onPressed: _next, child: Text(isLast ? 'Finish' : 'Next'))
                  : FilledButton.icon(
                      onPressed: _outcome?.problem == SpeechProblem.unavailable ? null : _say,
                      icon: const Icon(Icons.mic),
                      label: const Text('Try again'),
                    ),
            ),
            if (!_good) TextButton(onPressed: _next, child: Text(isLast ? 'Finish' : 'Skip')),
          ],
        );
    }
  }

  Widget _buildFinished(ThemeData theme) {
    final total = _unit.items.length;
    return Scaffold(
      appBar: AppBar(title: TitleText('Say it: ${_unit.title}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Icon(Icons.record_voice_over, size: 72, color: successColor(context)),
                      const SizedBox(height: 16),
                      Text('Speaking practice done', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      Text(
                        _available == false
                            ? 'You said $total phrases aloud.'
                            : 'Understood first time or after a retry: ${_said.length} of $total',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      Text('+$_earned XP', style: theme.textTheme.headlineSmall),
                      RewardsBanner(goalMet: _goalMet, badges: _badges),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
