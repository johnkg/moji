import 'package:flutter/material.dart';

import '../conversations/hub.dart';
import '../models/deck.dart';
import 'character_index.dart';
import 'component_practice.dart';
import 'locales.dart';

// Japanese verb readings below include the displayed kana ending.
// https://www.kanjipedia.jp/kanji/0007198600
// https://www.kanjipedia.jp/kanji/0003641700
// https://www.kanjipedia.jp/kanji/0001375100
// https://dict.revised.moe.edu.tw/dictView.jsp?ID=145012
// https://dict.revised.moe.edu.tw/dictView.jsp?ID=7065
// https://www.kanjipedia.jp/kotoba/0004429400
// https://zdic.net/hans/%E4%BD%93
const _entries = [
  ...CharacterPairs.pairs,
  ('Grove', '林', 'hayashi', '林', 'lín'),
  ('Forest', '森', 'mori', '森', 'sēn'),
  ('Rest', '休む', 'yasumu', '休', 'xiū'),
  ('Body', '体', 'karada', '体', 'tǐ'),
];

const _notes = {
  '木': '木 is the tree radical. Look for it twice in 林 and three times in 森.',
  '人': 'The person radical 人 appears as 亻 on the left of 休.',
  '林': 'Radical 木. Two trees stand side by side. Find 林 below 木 in 森.',
  '森': 'Radical 木. One tree sits above two more. In Mandarin, 森林 (sēnlín) means forest.',
  '体': 'Like 休, 体 has the person radical 亻 on the left. Compare the right sides. 本 in 体 has one more horizontal stroke than 木 in 休.',
  '休': 'Radical 人, written 亻 on the left. 木 is the other component. In Japanese, む completes the verb 休む.',
};

String _relationship(String ja, String zh) {
  if (ja == zh || ja == '休む') return 'Same character';
  if (ja == '魚' || ja == '馬') return 'Different written forms';
  return 'Different characters for a similar meaning';
}

class CharacterGuide extends StatefulWidget {
  const CharacterGuide({super.key, required this.decks, required this.lang});
  final List<Deck> decks;
  final String lang;

  @override
  State<CharacterGuide> createState() => _CharacterGuideState();
}

class _CharacterGuideState extends State<CharacterGuide> {
  final search = TextEditingController();
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void filter(String value) {
    search.text = value;
    setState(() => query = value.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final matches = [
      for (final entry in _entries)
        if ([entry.$1, entry.$2, entry.$3, entry.$4, entry.$5,
          if (['林', '森', '休'].contains(entry.$4)) '木',
          if (['人', '休', '体'].contains(entry.$4)) '人亻',
          if (entry.$4 == '体') '本',
        ].any((field) => field.toLowerCase().contains(query)))
          entry,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Character guide'), actions: [
        TextButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(
            builder: (_) => CharacterIndex(decks: widget.decks, lang: widget.lang),
          )),
          child: const Text('Index'),
        ),
      ]),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('A radical helps you look up a character. Components are the parts you can see. Try a family below or open Index → Parts.'),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.extension_outlined),
                  label: const Text('Practice parts'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute<void>(
                    builder: (_) => ComponentPractice(lang: widget.lang),
                  )),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: search,
                  decoration: const InputDecoration(labelText: 'Character, reading or meaning'),
                  onChanged: (value) => setState(() => query = value.trim().toLowerCase()),
                ),
                Wrap(spacing: 8, children: [
                  for (final (symbol, label) in const [('', 'All'), ('木', '木 Tree'), ('人', '人 Person')])
                    ChoiceChip(
                      label: Text(label),
                      selected: query == symbol,
                      onSelected: (_) => filter(symbol),
                    ),
                ]),
                const Text('Sample readings vary by word.'),
                if (matches.isEmpty) const Text('No matches in this guide'),
                for (final (meaning, ja, jr, zh, zr) in matches)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(meaning, style: Theme.of(context).textTheme.titleMedium),
                        Text(_relationship(ja, zh)),
                        const Divider(),
                        for (final (lang, name, form, reading) in [
                          ('ja', 'Japanese', ja, jr),
                          ('zh', 'Mandarin', zh, zr),
                        ])
                          Row(children: [
                            SizedBox(width: 82, child: Text(form, locale: scriptLocale(lang),
                                style: Theme.of(context).textTheme.headlineMedium)),
                            Expanded(child: Text('$name · $reading')),
                          ]),
                        if (_notes.containsKey(zh)) ...[
                          const SizedBox(height: 8),
                          Text(_notes[zh]!),
                        ],
                      ]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
