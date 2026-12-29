import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/custom_deck.dart';
import '../models/deck.dart';
import 'locales.dart';

class CustomDecks extends StatefulWidget {
  const CustomDecks({super.key, required this.app});
  final AppState app;

  @override
  State<CustomDecks> createState() => _CustomDecksState();
}

class _CustomDecksState extends State<CustomDecks> {
  bool busy = false;
  String? selection;
  String get lang => widget.app.stats.lang;

  Future<void> save(CustomDeck? old, CustomDeck? next) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.app.changeDeck(old, next);
      selection = next?.name;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save this change. Try again.')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> edit([CustomDeck? deck]) async {
    final form = GlobalKey<FormState>();
    var name = deck?.name ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(deck == null ? 'New deck' : 'Rename deck'),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: name,
            autofocus: true,
            maxLength: 40,
            decoration: const InputDecoration(labelText: 'Deck name'),
            onChanged: (value) => name = value.trim(),
            validator: (_) => CustomDeck.nameError(name, lang,
                widget.app.stats.customDecks.where((d) => d != deck)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, name);
            },
            child: Text(deck == null ? 'Create' : 'Rename'),
          ),
        ],
      ),
    );
    if (mounted && result != null) {
      await save(deck, CustomDeck(lang, result, deck?.keys ?? const <String>{}));
    }
  }

  Future<void> delete(CustomDeck deck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete deck?'),
        content: Text('Remove “${deck.name}”? Your saved cards and other decks will stay.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (mounted && confirmed == true) await save(deck, null);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final decks = app.stats.customDecks.where((d) => d.lang == lang).toList();
    final current = decks.isEmpty ? null :
        decks.firstWhere((d) => d.name == selection, orElse: () => decks.first);
    final saved = [
      for (final deck in app.decks.where((d) => d.lang == lang))
        for (final card in deck.cards)
          if (app.stats.bookmarks.contains(deck.keyFor(card))) (deck, card),
    ];
    final members = saved.where((pair) =>
        current?.keys.contains(pair.$1.keyFor(pair.$2)) ?? false).toList();
    return Scaffold(
      appBar: AppBar(title: Text('My decks · ${languageName(lang)}')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : () => edit(),
                  icon: const Icon(Icons.add),
                  label: const Text('New deck'),
                ),
                if (current == null)
                  const Text('Create a deck to practice a group of saved cards.')
                else ...[
                  Row(children: [
                    Expanded(child: DropdownButton<CustomDeck>(
                      isExpanded: true,
                      value: current,
                      items: [
                        for (final d in decks)
                          DropdownMenuItem(value: d, child: Text(d.name, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: busy ? null : (d) => setState(() => selection = d?.name),
                    )),
                    IconButton(tooltip: 'Rename deck', icon: const Icon(Icons.edit_outlined),
                        onPressed: busy ? null : () => edit(current)),
                    IconButton(tooltip: 'Delete deck', icon: const Icon(Icons.delete_outline),
                        onPressed: busy ? null : () => delete(current)),
                  ]),
                  FilledButton.icon(
                    icon: const Icon(Icons.style_outlined),
                    label: Text('Review deck (${members.length})'),
                    onPressed: busy || members.isEmpty ? null : () => showDialog<void>(
                      context: context,
                      builder: (_) => SavedReview(cards: members, title: current.name),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(saved.isEmpty
                      ? 'Bookmark cards in Dictionary to add them here.'
                      : 'Check to add, uncheck to remove. Cards stay saved. Removing a bookmark clears it from all decks.'),
                  for (final (source, card) in saved)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(card.front, locale: scriptLocale(lang)),
                      subtitle: Text([card.reading, card.meaning, source.title]
                          .where((s) => s.isNotEmpty).join(' · ')),
                      value: current.keys.contains(source.keyFor(card)),
                      onChanged: busy ? null : (checked) {
                        final key = source.keyFor(card);
                        final keys = {...current.keys};
                        if (checked == true) {
                          keys.add(key);
                        } else {
                          keys.remove(key);
                        }
                        save(current, CustomDeck(lang, current.name, keys));
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SavedReview extends StatefulWidget {
  const SavedReview({required this.cards, this.title = 'Saved'});
  final String title;
  final List<(Deck, StudyCard)> cards;

  @override
  State<SavedReview> createState() => SavedReviewState();
}

class SavedReviewState extends State<SavedReview> {
  int index = 0;
  bool revealed = false;

  @override
  Widget build(BuildContext context) {
    final (deck, card) = widget.cards[index];
    final last = index + 1 == widget.cards.length;
    return AlertDialog(
      scrollable: true,
      title: Text('${widget.title} · ${index + 1} of ${widget.cards.length}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(card.front, locale: scriptLocale(deck.lang),
            textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        if (revealed) ...[
          Text(card.reading),
          if (card.meaning.isNotEmpty) Text(card.meaning),
        ] else
          const Text('Recall the reading and meaning.'),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        FilledButton(
          onPressed: () {
            if (revealed && last) {
              Navigator.pop(context);
            } else {
              setState(() {
                if (revealed) index++;
                revealed = !revealed;
              });
            }
          },
          child: Text(!revealed ? 'Reveal' : last ? 'Finish' : 'Next'),
        ),
      ],
    );
  }
}
