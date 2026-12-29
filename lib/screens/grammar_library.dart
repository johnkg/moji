import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/grammar.dart';
import 'locales.dart';

class GrammarLibrary extends StatefulWidget {
  const GrammarLibrary({super.key, required this.lang, required this.app});
  final AppState app;
  final String lang;

  @override
  State<GrammarLibrary> createState() => _GrammarLibraryState();
}

class _GrammarLibraryState extends State<GrammarLibrary> {
  final search = TextEditingController();
  String query = '';
  bool saving = false;

  Future<void> toggle() async {
    setState(() => saving = true);
    try {
      await widget.app.toggleGrammarReadings(widget.lang);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save reading preference. Try again.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final visible = !widget.app.stats.hiddenGrammarReadings.contains(lang);
    final script = lang == 'ja' ? 'romaji' : 'pinyin';
    final points = beginnerGrammar[lang]!;
    final results = points.where((p) => p.matches(query)).toList();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Grammar library'), actions: [
        IconButton(
          tooltip: visible ? 'Hide $script' : 'Show $script',
          onPressed: saving ? null : toggle,
          icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
        ),
      ]),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              children: [
                Text('${languageName(lang)} · Beginner', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                TextField(
                  controller: search,
                  decoration: InputDecoration(
                    labelText: 'Find a pattern or example',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: query.isEmpty ? null : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        search.clear();
                        setState(() => query = '');
                      },
                    ),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
                const SizedBox(height: 12),
                Text(results.isEmpty
                    ? 'No matches. Try a shorter phrase or a reading without accents.'
                    : '${results.length} of ${points.length} patterns'),
                for (final point in results)
                  Card(
                    margin: const EdgeInsets.only(top: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(point.pattern, locale: scriptLocale(lang),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.primary)),
                          Text(point.use, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(point.note, locale: scriptLocale(lang)),
                          const Divider(height: 24),
                          Text(point.example, locale: scriptLocale(lang),
                              style: theme.textTheme.titleLarge),
                          if (visible) Text(point.reading),
                          const SizedBox(height: 4),
                          Text(point.translation),
                        ],
                      ),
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
