import 'package:flutter/material.dart';

/// Practice is local to this route and never changes review or lesson state.
class ReadingPlans extends StatefulWidget {
  const ReadingPlans({super.key, required this.lang});

  final String lang;

  String get title => lang == 'ja' ? 'A library visit' : 'Today and tomorrow';

  @override
  State<ReadingPlans> createState() => _ReadingPlansState();
}

class _ReadingPlansState extends State<ReadingPlans> {
  // Recombine ja_read_sentences cards 18, 20, 21, 22, 25 and 27.
  static const _jaLines = [
    ('ともだちと としょかんに いきます。', 'Tomodachi to toshokan ni ikimasu.'),
    ('としょかんで ほんを よみます。', 'Toshokan de hon o yomimasu.'),
    ('いえで おんがくを ききます。', 'Ie de ongaku o kikimasu.'),
  ];
  static const _jaQuestions = [
    (
      prompt: 'Who goes to the library with the writer?',
      choices: ['A teacher', 'A friend'],
      answer: 1,
      line: 0,
      hint: 'Look at the word before と (with) in the first line.',
      explanation: 'ともだち means friend. ともだちと means with a friend.',
    ),
    (
      prompt: 'What does the writer do at home?',
      choices: ['Listen to music', 'Read a book', 'Study'],
      answer: 0,
      line: 2,
      hint: 'Find いえ (home). The particle で marks where the action happens.',
      explanation: 'いえで means at home. The writer listens to music there and reads at the library.',
    ),
  ];

  // Recombine zh_read_sentences cards 36 to 40.
  static const _zhLines = [
    ('今天上午我看书。', 'Jīntiān shàngwǔ wǒ kàn shū.'),
    ('今天下午我去学校。', 'Jīntiān xiàwǔ wǒ qù xuéxiào.'),
    ('明天我去北京。', 'Míngtiān wǒ qù Běijīng.'),
  ];
  static const _zhQuestions = [
    (
      prompt: 'When does the writer go to school?',
      choices: ['This morning', 'This afternoon', 'Tomorrow'],
      answer: 1,
      line: 1,
      hint: 'Find 去学校 (go to school). Read the time at the start of that line.',
      explanation: '今天下午 means this afternoon. 上午 is the morning, when the writer reads.',
    ),
    (
      prompt: 'Where will the writer go tomorrow?',
      choices: ['Beijing', 'School'],
      answer: 0,
      line: 2,
      hint: 'Find 明天 (tomorrow). Look for the place after 去.',
      explanation: '明天 means tomorrow. 去北京 means go to Beijing.',
    ),
  ];

  bool _showReading = false;
  int _index = 0;
  int? _selected;
  final _retried = <int>{};

  @override
  Widget build(BuildContext context) {
    final japanese = widget.lang == 'ja';
    final lines = japanese ? _jaLines : _zhLines;
    final questions = japanese ? _jaQuestions : _zhQuestions;
    final aid = japanese ? 'romaji' : 'pinyin';
    final q = questions[_index];
    final correct = _selected == q.answer;
    final last = _index == questions.length - 1;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(japanese
              ? 'Read about the visit. Look for a companion and two places.'
              : 'Read the plans. Match each time to an activity.'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in lines) ...[
                    Text(line.$1, style: text.headlineSmall),
                    if (_showReading) Text(line.$2),
                    const SizedBox(height: 8),
                  ],
                  TextButton(
                    onPressed: () => setState(() => _showReading = !_showReading),
                    child: Text(_showReading ? 'Hide $aid' : 'Show $aid'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Question ${_index + 1} of ${questions.length}', style: text.labelLarge),
          Text(q.prompt, style: text.titleLarge),
          for (int i = 0; i < q.choices.length; i++)
            OutlinedButton(
              onPressed: correct
                  ? null
                  : () => setState(() {
                        _selected = i;
                        if (i != q.answer) _retried.add(_index);
                      }),
              child: Text(q.choices[i]),
            ),
          if (_selected != null)
            Semantics(
              liveRegion: true,
              child: Text(correct
                  ? 'Correct. ${q.choices[q.answer]}. ${q.explanation}'
                  : 'Try again. ${q.hint}'),
            ),
          if (correct && last && _retried.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Questions you retried', style: text.titleMedium),
                    for (final index in _retried) ...[
                      const SizedBox(height: 12),
                      Text('${index + 1}. ${questions[index].prompt}'),
                      Text(lines[questions[index].line].$1, style: text.titleLarge),
                      if (_showReading) Text(lines[questions[index].line].$2),
                    ],
                  ],
                ),
              ),
            ),
          if (correct)
            FilledButton(
              onPressed: () => setState(() {
                _index = last ? 0 : _index + 1;
                _selected = null;
                if (last) {
                  _showReading = false;
                  _retried.clear();
                }
              }),
              child: Text(last ? 'Read again' : 'Next question'),
            ),
        ],
      ),
    );
  }
}
