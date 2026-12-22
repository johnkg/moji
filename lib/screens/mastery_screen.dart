import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../app_state.dart';
import '../models/deck.dart';
import '../srs/scheduler.dart';
import 'locales.dart';
import 'study_screen.dart';

enum Mastery {
  unseen('New', Icons.remove_rounded),
  revisit('Revisit', Icons.refresh_rounded),
  learning('Learning', Icons.timelapse_rounded),
  retained('Retained', Icons.check_rounded);

  const Mastery(this.label, this.icon);
  final String label;
  final IconData icon;

  static Mastery of(CardState? state, int misses, DateTime now) {
    if (misses > 0) return revisit;
    if (state == null) return unseen;
    if (state.isDue(now)) return revisit;
    return state.intervalDays >= 21 ? retained : learning;
  }
}

class MasteryScreen extends StatelessWidget {
  const MasteryScreen({super.key, required this.app, required this.lang});
  final AppState app;
  final String lang;
  static const scripts = {
    'ja_hiragana',
    'ja_hiragana_extra',
    'ja_katakana',
    'ja_katakana_extra',
    'ja_kanji',
    'zh_hanzi'
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = [
      scheme.surfaceContainerHighest,
      scheme.errorContainer,
      scheme.primaryContainer,
      successContainer(context)
    ];
    final inks = [
      scheme.onSurface,
      scheme.onErrorContainer,
      scheme.onPrimaryContainer,
      onSuccessContainer(context)
    ];
    return Scaffold(
        appBar: AppBar(title: const Text('Character mastery')),
        body: ListenableBuilder(
            listenable: app,
            builder: (context, _) {
              final now = DateTime.now();
              Mastery level(Deck deck, StudyCard card) {
                final key = deck.keyFor(card);
                return Mastery.of(app.progress[key], app.stats.mistakes[key] ?? 0, now);
              }

              final decks = app.decks.where((d) => d.lang == lang && scripts.contains(d.id));
              final values = [
                for (final d in decks)
                  for (final card in d.cards) level(d, card)
              ];
              return ListView(padding: const EdgeInsets.all(16), children: [
                Text('${languageName(lang)} · ${values.length} cards', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final m in Mastery.values)
                    Chip(
                        backgroundColor: colors[m.index],
                        avatar: Icon(m.icon, size: 16, color: inks[m.index]),
                        label: Text('${m.label}  ${values.where((v) => v == m).length}',
                            style: TextStyle(color: inks[m.index]))),
                ]),
                const SizedBox(height: 12),
                const Text(
                    'Revisit cards are due or need more practice. Retained cards have a review interval of at least 21 days. Tap a tile for details.'),
                for (final d in decks) ...[
                  ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(d.title, style: theme.textTheme.titleMedium),
                      trailing: TextButton(
                          onPressed: () => Navigator.push(
                              context, MaterialPageRoute<void>(builder: (_) => StudyScreen(app: app, deck: d))),
                          child: const Text('Study deck'))),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final card in d.cards)
                      Builder(builder: (context) {
                        final m = level(d, card);
                        return Semantics(
                            label: m.label,
                            child: Material(
                                color: colors[m.index],
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => showDialog<void>(
                                        context: context,
                                        builder: (dialog) => AlertDialog(
                                                title: Text(card.front, locale: scriptLocale(lang)),
                                                content: Text([
                                                  card.reading,
                                                  if (card.meaning.isNotEmpty) card.meaning,
                                                  m.label
                                                ].join(' · ')),
                                                actions: [
                                                  IconButton(
                                                      tooltip: 'Listen',
                                                      onPressed: () => app.speaker.speak(card.front, lang),
                                                      icon: const Icon(Icons.volume_up)),
                                                  TextButton(
                                                      onPressed: () => Navigator.pop(dialog),
                                                      child: const Text('Close'))
                                                ])),
                                    child: SizedBox(
                                        width: 58,
                                        height: 58,
                                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                          FittedBox(
                                              child: Text(card.front,
                                                  locale: scriptLocale(lang),
                                                  style: TextStyle(fontSize: 22, color: inks[m.index]))),
                                          Icon(m.icon, size: 14, color: inks[m.index])
                                        ])))));
                      }),
                  ]),
                ]
              ]);
            }));
  }
}
