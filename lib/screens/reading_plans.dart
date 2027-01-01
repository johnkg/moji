import 'package:flutter/material.dart';

/// Recombines the time expressions and actions in zh_read_sentences 36 to 40.
/// Practice is local to this route and never changes review or lesson state.
class ReadingPlans extends StatefulWidget {
  const ReadingPlans({super.key});

  @override
  State<ReadingPlans> createState() => _ReadingPlansState();
}

class _ReadingPlansState extends State<ReadingPlans> {
  static const _lines = [
    ('今天上午我看书。', 'Jīntiān shàngwǔ wǒ kàn shū.'),
    ('今天下午我去学校。', 'Jīntiān xiàwǔ wǒ qù xuéxiào.'),
    ('明天我去北京。', 'Míngtiān wǒ qù Běijīng.'),
  ];
  static const _questions = [
    (
      prompt: 'When does the writer go to school?',
      choices: ['This morning', 'This afternoon', 'Tomorrow'],
      answer: 1,
      hint: 'Find 去学校 (go to school). Read the time at the start of that line.',
      explanation: '今天下午 means this afternoon. 上午 is the morning, when the writer reads.',
    ),
    (
      prompt: 'Where will the writer go tomorrow?',
      choices: ['Beijing', 'School'],
      answer: 0,
      hint: 'Find 明天 (tomorrow). Look for the place after 去.',
      explanation: '明天 means tomorrow. 去北京 means go to Beijing.',
    ),
  ];

  bool _pinyin = false;
  int _index = 0;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final correct = _selected == q.answer;
    final last = _index == _questions.length - 1;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Today and tomorrow')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Read the plans. Match each time to an activity.'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in _lines) ...[
                    Text(line.$1, style: text.headlineSmall),
                    if (_pinyin) Text(line.$2),
                    const SizedBox(height: 8),
                  ],
                  TextButton(
                    onPressed: () => setState(() => _pinyin = !_pinyin),
                    child: Text(_pinyin ? 'Hide pinyin' : 'Show pinyin'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Question ${_index + 1} of ${_questions.length}', style: text.labelLarge),
          Text(q.prompt, style: text.titleLarge),
          for (int i = 0; i < q.choices.length; i++)
            OutlinedButton(
              onPressed: correct ? null : () => setState(() => _selected = i),
              child: Text(q.choices[i]),
            ),
          if (_selected != null)
            Semantics(
              liveRegion: true,
              child: Text(correct
                  ? 'Correct. ${q.choices[q.answer]}. ${q.explanation}'
                  : 'Try again. ${q.hint}'),
            ),
          if (correct)
            FilledButton(
              onPressed: () => setState(() {
                _index = last ? 0 : _index + 1;
                _selected = null;
                if (last) _pinyin = false;
              }),
              child: Text(last ? 'Read again' : 'Next question'),
            ),
        ],
      ),
    );
  }
}
