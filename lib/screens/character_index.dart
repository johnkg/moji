import 'package:flutter/material.dart';

import '../models/deck.dart';
import '../models/reading_search.dart';
import 'locales.dart';

/// Only group exact forms. A translation or an alternate spelling is not
/// evidence that two characters are interchangeable.
Map<String, Map<String, StudyCard>> characterIndex(List<Deck> decks, String lang) {
  final index = <String, Map<String, StudyCard>>{};
  for (final code in [lang, lang == 'ja' ? 'zh' : 'ja']) {
    final id = code == 'ja' ? 'ja_kanji' : 'zh_hanzi';
    for (final deck in decks.where((d) => d.id == id && d.lang == code)) {
      for (final card in deck.cards) {
        (index[card.front] ??= {})[code] = card;
      }
    }
  }
  return index;
}

class CharacterIndex extends StatefulWidget {
  const CharacterIndex({super.key, required this.decks, required this.lang, required this.notes});
  final List<Deck> decks;
  final String lang;
  final Map<String, String> notes;

  @override
  State<CharacterIndex> createState() => _CharacterIndexState();
}

class _CharacterIndexState extends State<CharacterIndex> {
  late final index = characterIndex(widget.decks, widget.lang);
  final search = TextEditingController();
  String query = '';
  String scope = 'all';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  bool matches(Map<String, StudyCard> cards) {
    if (scope == 'both' && cards.length != 2) return false;
    if (scope == 'ja' || scope == 'zh') {
      if (!cards.containsKey(scope)) return false;
    }
    if (query.isEmpty) return true;
    return cards.entries.any((entry) {
      if (scope != 'all' && scope != 'both' && entry.key != scope) return false;
      final card = entry.value;
      return [card.front, card.reading, card.meaning]
          .any((field) => searchable(field).contains(query));
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = index.entries.where((e) => matches(e.value)).toList();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Character index')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: results.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TextField(
                      controller: search,
                      decoration: InputDecoration(
                        labelText: 'Character, reading or meaning',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: search.text.isEmpty ? null : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            search.clear();
                            setState(() => query = '');
                          },
                        ),
                      ),
                      onChanged: (value) => setState(() => query = searchable(value)),
                    ),
                    Wrap(spacing: 6, children: [
                      for (final (code, label) in const [
                        ('all', 'All'), ('ja', 'Kanji'), ('zh', 'Hanzi'), ('both', 'Both'),
                      ])
                        ChoiceChip(
                          showCheckmark: false,
                          label: Text(label),
                          selected: scope == code,
                          onSelected: (_) => setState(() => scope = code),
                        ),
                    ]),
                    Text('Matching forms: ${results.length}', style: theme.textTheme.titleMedium),
                    const Text('Both shows identical forms in the two decks. Meanings can differ.'),
                    if (results.isEmpty) const Text('No matches. Try another deck or reading.'),
                    const SizedBox(height: 8),
                  ]);
                }
                final entry = results[i - 1];
                final note = widget.notes[entry.key];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (final item in entry.value.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            Text(item.value.front, locale: scriptLocale(item.key),
                                style: theme.textTheme.headlineLarge),
                            const SizedBox(width: 16),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${languageName(item.key)} · ${item.value.reading}',
                                  style: theme.textTheme.titleMedium),
                              Text(item.value.meaning),
                            ])),
                          ]),
                        ),
                      if (note != null) ...[const Divider(), Text(note)],
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
