import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/badges.dart';
import '../models/deck.dart';
import '../srs/scheduler.dart';
import '../widgets/rewards.dart';
import 'locales.dart';

/// One review session. For a [deck]: due cards, then a few new ones. For [mixedLang]: the
/// cards that need the most work from every deck of that language.
class StudyScreen extends StatefulWidget {
  const StudyScreen({
    super.key,
    required this.app,
    this.deck,
    this.mixedLang,
    this.practiceMore = false,
  }) : assert(deck != null || mixedLang != null, 'give a deck or a language');

  final AppState app;
  final Deck? deck;
  final String? mixedLang;

  /// Mixed review only: practise the weakest cards that are not due yet.
  final bool practiceMore;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late final List<ReviewCard> _queue;
  int _done = 0;
  bool _revealed = false;
  bool _currentIsNew = false;
  bool _saving = false;
  bool _goalMet = false;
  final List<BadgeDef> _badges = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final deck = widget.deck;
    _queue = deck != null
        ? [for (final card in widget.app.buildSession(deck, now)) ReviewCard(deck, card)]
        : widget.app.buildMixedSession(widget.mixedLang!, now, practiceMore: widget.practiceMore);
    _prepareCurrent();
  }

  /// New cards are shown with the answer, so there is something to learn.
  void _prepareCurrent() {
    _currentIsNew =
        _queue.isNotEmpty && widget.app.isNew(_queue.first.deck, _queue.first.card);
    _revealed = _currentIsNew;
  }

  Future<void> _speak() async {
    if (_queue.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final item = _queue.first;
    final ok = await widget.app.speaker.speak(item.card.front, item.deck.lang);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text('No ${languageName(item.deck.lang)} voice on this device.')),
      );
    }
  }

  void _reveal() {
    setState(() => _revealed = true);
    _speak();
  }

  Future<void> _grade(Grade grade) async {
    if (_saving || _queue.isEmpty) return;
    setState(() => _saving = true);
    final item = _queue.first;
    await widget.app.grade(item.deck, item.card, grade, DateTime.now());
    if (!mounted) return;
    setState(() {
      _goalMet = _goalMet || widget.app.takeGoalMet();
      _badges.addAll(widget.app.takeNewBadges());
      _queue.removeAt(0);
      if (grade == Grade.again) {
        _queue.add(item);
      } else {
        _done++;
      }
      _prepareCurrent();
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck != null ? widget.deck!.title : 'Mixed review: ${languageName(widget.mixedLang!)}'),
      ),
      body: SafeArea(
        child: _queue.isEmpty ? _buildFinished(context) : _buildCard(context),
      ),
    );
  }

  Widget _buildFinished(BuildContext context) {
    final message = _done == 0
        ? 'Nothing due right now. Come back later.'
        : 'Session done. $_done cards reviewed.';
    final mixed = widget.mixedLang != null;
    final canPractice = mixed &&
        !widget.practiceMore &&
        widget.app.weakCards(widget.mixedLang!, DateTime.now()).isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            RewardsBanner(goalMet: _goalMet, badges: _badges),
            const SizedBox(height: 16),
            if (canPractice) ...[
              OutlinedButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => StudyScreen(
                      app: widget.app,
                      mixedLang: widget.mixedLang,
                      practiceMore: true,
                    ),
                  ),
                ),
                child: const Text('Practise the cards you forget most'),
              ),
              const SizedBox(height: 8),
            ],
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final item = _queue.first;
    final card = item.card;
    final theme = Theme.of(context);
    final total = _done + _queue.length;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LinearProgressIndicator(value: total == 0 ? 0 : _done / total),
          const SizedBox(height: 8),
          Text(
            _currentIsNew ? 'New' : '${_queue.length} left',
            style: theme.textTheme.labelLarge,
          ),
          if (widget.deck == null) Text(item.deck.title, style: theme.textTheme.bodySmall),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        card.front,
                        locale: scriptLocale(item.deck.lang),
                        style: const TextStyle(fontSize: 96),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_revealed) ...[
                      Text(card.reading, style: theme.textTheme.headlineMedium),
                      if (card.meaning.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          card.meaning,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                      const SizedBox(height: 16),
                      IconButton.filledTonal(
                        tooltip: 'Listen',
                        iconSize: 32,
                        icon: const Icon(Icons.volume_up),
                        onPressed: _speak,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (!_revealed)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _reveal,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Show answer'),
                ),
              ),
            )
          else
            Row(
              children: [
                _gradeButton('Again', Grade.again),
                _gradeButton('Hard', Grade.hard),
                _gradeButton('Good', Grade.good),
                _gradeButton('Easy', Grade.easy),
              ],
            ),
        ],
      ),
    );
  }

  Widget _gradeButton(String label, Grade grade) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton.tonal(
          onPressed: _saving ? null : () => _grade(grade),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
          child: FittedBox(child: Text(label)),
        ),
      ),
    );
  }
}
