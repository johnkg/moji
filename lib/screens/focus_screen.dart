import '../models/badges.dart';
import '../widgets/rewards.dart';
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/mascot.dart';
import '../theme/app_theme.dart';
import 'locales.dart';

/// A short, ranked set of recall questions. Choices stay fixed across rebuilds.
class FocusScreen extends StatefulWidget {
  FocusScreen({super.key, required this.app, required this.cards}) : assert(cards.length > 0);
  final AppState app;
  final List<ReviewCard> cards;
  @override
  State<FocusScreen> createState() => _FocusState();
}

class _FocusState extends State<FocusScreen> {
  int index = 0;
  int score = 0;
  final badges = <BadgeDef>[];
  bool goalMet = false;
  bool saving = false;
  bool done = false;
  String? picked;
  ReviewCard get item => widget.cards[index];
  String get answer => item.card.meaning.isEmpty ? item.card.reading : item.card.meaning;
  late List<String> choices = options();
  List<String> options() {
    final others = item.deck.cards
        .where((c) => c.front != item.card.front)
        .map((c) => c.meaning.isEmpty ? c.reading : c.meaning)
        .toSet()
      ..remove(answer);
    final shuffled = others.toList()..shuffle();
    return [answer, ...shuffled.take(3)]..shuffle();
  }

  Future<void> pick(String value) async {
    if (picked != null) return;
    final ok = value == answer;
    setState(() {
      picked = value;
      saving = true;
      if (ok) score++;
    });
    await widget.app.recordRecall(item, ok, DateTime.now());
    goalMet = widget.app.takeGoalMet() || goalMet;
    badges.addAll(widget.app.takeNewBadges());
    if (mounted) setState(() => saving = false);
  }

  void next() {
    setState(() {
      if (index + 1 == widget.cards.length) {
        done = true;
      } else {
        index++;
        choices = options();
        picked = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = item.deck.lang;
    final total = widget.cards.length;
    final ok = picked == answer;
    return Scaffold(
        appBar: AppBar(title: const Text('Quick recall')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: ListView(padding: const EdgeInsets.all(20), children: [
                      LinearProgressIndicator(value: done ? 1 : (index + (picked == null ? 0 : 1)) / total),
                      const SizedBox(height: 24),
                      if (done) ...[
                        const Center(child: Mascot(happy: true, celebrate: true)),
                        const SizedBox(height: 32),
                        Text('$score of $total correct · +$score XP',
                            textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 16),
                        RewardsBanner(goalMet: goalMet, badges: badges),
                        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
                      ] else ...[
                        Text('${item.deck.title} · ${index + 1} of $total', textAlign: TextAlign.center),
                        const SizedBox(height: 14),
                        Text(item.card.front,
                            locale: scriptLocale(lang),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineLarge),
                        Center(
                            child: IconButton(
                                tooltip: 'Listen',
                                icon: const Icon(Icons.volume_up_rounded),
                                onPressed: () => widget.app.speaker.speak(item.card.front, lang))),
                        for (final choice in choices)
                          Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                      disabledBackgroundColor: picked == null
                                          ? null
                                          : choice == answer
                                              ? successContainer(context)
                                              : choice == picked
                                                  ? theme.colorScheme.errorContainer
                                                  : null,
                                      disabledForegroundColor: choice == answer
                                          ? onSuccessContainer(context)
                                          : theme.colorScheme.onSurface),
                                  onPressed: picked == null ? () => pick(choice) : null,
                                  child: Text(choice, textAlign: TextAlign.center))),
                        if (picked != null) ...[
                          const SizedBox(height: 16),
                          Row(children: [
                            Mascot(key: ValueKey(index), happy: ok),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(
                                    '${ok ? "Correct!" : "Keep practising"}  ·  ${item.card.reading}  ${item.card.meaning}'))
                          ]),
                          const SizedBox(height: 16),
                          FilledButton(
                              onPressed: saving ? null : next,
                              child: Text(index + 1 == total ? 'See results' : 'Next')),
                        ]
                      ]
                    ])))));
  }
}
