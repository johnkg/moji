import 'package:flutter/material.dart';

import '../models/component_prompt.dart';
import 'locales.dart';

/// Session-only practice. No grading, scheduling or progress writes.
class ComponentPractice extends StatefulWidget {
  const ComponentPractice({super.key, required this.lang});
  final String lang;

  @override
  State<ComponentPractice> createState() => _ComponentPracticeState();
}

class _ComponentPracticeState extends State<ComponentPractice> {
  late List<ComponentPrompt> round = componentPrompts[widget.lang]!;
  // Keep positions stable while feedback is visible, then vary them on retry.
  late List<String> options = List<String>.of(round.first.choices)..shuffle();
  final missed = <ComponentPrompt>[];
  bool transfer = false;
  int index = 0;
  String? selected;

  void restart(List<ComponentPrompt> questions, {bool? asTransfer}) {
    setState(() {
      transfer = asTransfer ?? transfer;
      round = List.of(questions);
      options = List<String>.of(round.first.choices)..shuffle();
      missed.clear();
      index = 0;
      selected = null;
    });
  }

  Widget summary() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text(transfer ? 'Shape challenge complete' : 'Round complete', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 12),
    Text('${round.length - missed.length} of ${round.length} correct'),
    const SizedBox(height: 16),
    if (missed.isNotEmpty)
      FilledButton(onPressed: () => restart(missed), child: const Text('Retry missed')),
    if (!transfer) ...[
      const SizedBox(height: 12),
      const Text('Two more questions. Recall a part, then spot it in a new position.'),
    ],
    FilledButton.tonal(
      onPressed: () => restart(transferPrompts[widget.lang]!, asTransfer: true),
      child: Text(transfer ? 'Replay challenge' : 'Try a new shape'),
    ),
    OutlinedButton(
      onPressed: () => restart(componentPrompts[widget.lang]!, asTransfer: false),
      child: const Text('Practice again'),
    ),
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to guide')),
  ]);

  Widget question(ComponentPrompt item) {
    final theme = Theme.of(context);
    final locale = scriptLocale(widget.lang);
    final answered = selected != null;
    final target = transfer && !item.reverse;
    final dictionary = widget.lang == 'ja' ? 'Jitenon' : 'Hàndiǎn';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${index + 1} of ${round.length} · ${item.lookup ? 'Dictionary radical' : 'Visible part'}',
          style: theme.textTheme.titleMedium),
      const SizedBox(height: 12),
      LinearProgressIndicator(value: (index + (answered ? 1 : 0)) / round.length),
      const SizedBox(height: 20),
      Card(
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(item.cue, locale: locale, textAlign: TextAlign.center,
              style: theme.textTheme.displayLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
        ),
      ),
      const SizedBox(height: 16),
      Text(item.question, locale: locale, style: theme.textTheme.titleLarge),
      const SizedBox(height: 16),
      Row(children: [
        for (final option in options)
          Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: answered && option == item.answer
                    ? theme.colorScheme.secondaryContainer : null,
              ),
              onPressed: answered ? null : () {
                if (selected != null) return;
                setState(() {
                  selected = option;
                  if (option != item.answer) missed.add(item);
                });
              },
              child: Text(option, locale: locale, style: theme.textTheme.headlineMedium?.copyWith(
                color: answered && option == item.answer
                    ? theme.colorScheme.onSecondaryContainer : theme.colorScheme.onSurface,
              )),
            ),
          )),
      ]),
      const SizedBox(height: 18),
      if (answered) ...[
        Semantics(liveRegion: true, child: Text(
          selected == item.answer ? 'Correct · ${item.answer}' : 'You chose $selected. Answer · ${item.answer}',
          locale: locale, style: theme.textTheme.titleMedium,
        )),
        const SizedBox(height: 8),
        if (target) ...[
          Text('${transferPrompts[widget.lang]!.first.cue}  →  ${item.cue}  →  ${item.form}',
              textAlign: TextAlign.center, locale: locale, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
        ],
        Text(item.parts.note, locale: locale),
        if (target) ...[
          const SizedBox(height: 8),
          Text('$dictionary lists ${item.form} under ${item.parts.radical}. '
              'The shape comparison is a study aid. It does not explain the character’s origin.',
              locale: locale),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => setState(() {
            if (selected == null) return;
            index++;
            if (index < round.length) options = List<String>.of(round[index].choices)..shuffle();
            selected = null;
          }),
          child: Text(index + 1 == round.length ? 'See results' : 'Next'),
        ),
      ] else
        const Text('Look at the printed shape. A dictionary may use only one part for lookup.'),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(transfer ? 'Shape challenge' : '${languageName(widget.lang)} · Parts')),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            key: ValueKey(index),
            padding: const EdgeInsets.all(20),
            child: index == round.length ? summary() : question(round[index]),
          ),
        ),
      ),
    ),
  );
}
