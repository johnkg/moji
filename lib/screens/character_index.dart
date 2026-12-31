import 'package:flutter/material.dart';

import '../models/deck.dart';
import '../models/character_parts.dart';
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
  const CharacterIndex({super.key, required this.decks, required this.lang});
  final List<Deck> decks;
  final String lang;

  @override
  State<CharacterIndex> createState() => _CharacterIndexState();
}

class _CharacterIndexState extends State<CharacterIndex> {
  late final index = characterIndex(widget.decks, widget.lang);
  final search = TextEditingController();
  String query = '';
  String scope = 'all';
  bool partsMode = false;
  bool radicalsOnly = false;

  void setQuery(String value) {
    search.text = value;
    setState(() => query = value);
  }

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
    if (partsMode) {
      final parts = characterParts[cards.values.first.front];
      return parts != null && parts.matches(query, radicalsOnly: radicalsOnly, scope: scope);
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
      appBar: AppBar(
        title: Text(partsMode ? 'Radicals and parts' : 'Character index'),
        actions: [
          TextButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              search.clear();
              setState(() {
                query = '';
                partsMode = !partsMode;
                radicalsOnly = false;
              });
            },
            child: Text(partsMode ? 'Index' : 'Parts'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView.builder(
              key: ValueKey(partsMode),
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: results.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TextField(
                      controller: search,
                      decoration: InputDecoration(
                        labelText: partsMode ? 'Try 女, 也 or 月' : 'Character, reading or meaning',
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
                    if (partsMode) ...[
                      const Text('A radical is a dictionary lookup key. Visible parts describe the shape. Memory tips are invented study aids.'),
                      Wrap(spacing: 6, children: [
                        FilterChip(
                          label: const Text('Radicals only'),
                          selected: radicalsOnly,
                          onSelected: (value) => setState(() => radicalsOnly = value),
                        ),
                        for (final symbol in const ['木', '人', '女', '日', '口', '田', '目', '雨', '艹', '月', '一', '十', '子', '囗', '二', '丨', '匕', '八', '亠', '彳', '讠', '乙', '丿', '灬', '食', '斤', '冂'])
                          ChoiceChip(
                            label: Text(symbol),
                            selected: query == symbol,
                            onSelected: (value) => setQuery(value ? symbol : ''),
                          ),
                      ]),
                    ],
                    Text('Matching forms: ${results.length}', style: theme.textTheme.titleMedium),
                    if (!partsMode) const Text('Both shows identical forms in the two decks. Meanings can differ.'),
                    if (results.isEmpty) Text(partsMode
                        ? 'No matching notes. Try another deck or turn off Radicals only.'
                        : 'No matches. Try another deck or reading.'),
                    const SizedBox(height: 8),
                  ]);
                }
                final entry = results[i - 1];
                final parts = characterParts[entry.key];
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
                      if (parts != null) ...[
                        const Divider(),
                        if (parts.mandarinRadical != null) ...[
                          Text('Japanese radical · ${parts.radical}', style: theme.textTheme.titleSmall),
                          Text('Mandarin radical · ${parts.mandarinRadical}', style: theme.textTheme.titleSmall),
                        ] else
                          Text('Dictionary radical · ${parts.radical}', style: theme.textTheme.titleSmall),
                        if (parts.alternate != null) Text('Alternate radical · ${parts.alternate}'),
                        if (parts.other != null) Text('Other visible part · ${parts.other}'),
                        Text(parts.note),
                        if (parts.memory != null) Text('Memory tip · ${parts.memory}'),
                      ],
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
