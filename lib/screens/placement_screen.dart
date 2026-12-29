import 'package:flutter/material.dart';

import '../app_state.dart';
import 'locales.dart';

Map<String, String> startingPaths(String lang) => {
  'speaking': 'First phrases',
  if (lang == 'ja') 'hiragana': 'Hiragana' else 'pinyin': 'Pinyin',
  'sentences': 'Everyday sentences',
};

// The first two items sample the first units of ja_hiragana / zh_pinyin.
// The last two use the first three units of the respective speaking course.
typedef CheckItem = ({String prompt, List<String> options, int answer});
const startingChecks = <String, List<CheckItem>>{
  'ja': [
    (prompt: 'Which hiragana is read “ki”?', options: ['か', 'き', 'こ'], answer: 1),
    (prompt: 'How do you read し?', options: ['shi', 'su', 'sa'], answer: 0),
    (prompt: 'You just woke up. Which greeting fits the morning?',
      options: ['こんばんは', 'ありがとう', 'おはよう'], answer: 2),
    (prompt: 'A friend hands you a gift. How do you say thanks?',
      options: ['ありがとう', 'いいえ', 'さようなら'], answer: 0),
  ],
  'zh': [
    (prompt: 'Which pinyin syllable starts with a strong puff of air?',
      options: ['bā', 'mā', 'pā'], answer: 2),
    (prompt: 'Which initial sounds like the t in “star”, without a strong puff?',
      options: ['t', 'd', 'n'], answer: 1),
    (prompt: 'You are leaving a café. How do you say goodbye?',
      options: ['再见', '早上好', '你好'], answer: 0),
    (prompt: 'You want to ask the price of a notebook. Which phrase fits?',
      options: ['不客气', '多少钱', '对不起'], answer: 1),
  ],
};

String suggestedPath(String lang, int reading, int phrases) {
  if (reading < 2) return lang == 'ja' ? 'hiragana' : 'pinyin';
  return phrases < 2 ? 'speaking' : 'sentences';
}

/// First run returns a choice for the welcome screen to confirm. From Profile
/// the user explicitly applies a choice to their existing learning path.
class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key, required this.lang, this.app});
  final String lang;
  final AppState? app;

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  int step = 0;
  int reading = 0;
  int phrases = 0;
  String? choice;
  bool saving = false;

  void answer(bool correct) {
    setState(() {
      if (correct) {
        if (step < 2) {
          reading++;
        } else {
          phrases++;
        }
      }
      step++;
    });
  }

  Future<void> apply(String path) async {
    final app = widget.app;
    if (app == null) {
      Navigator.pop(context, path);
      return;
    }
    setState(() => saving = true);
    try {
      final course = app.courses.firstWhere((c) => c.id == '${widget.lang}_${path}_course');
      if (app.unitsDoneIn(course) == course.units.length) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Already finished. Choose another path or revisit it in Learn.')));
        return;
      }
      await app.startCourse(course, app.stats.goal);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Starting point saved. Open Learn to continue.')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save your choice. Try again.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final items = startingChecks[lang]!;
    final paths = startingPaths(lang);
    final suggested = suggestedPath(lang, reading, phrases);
    final selected = choice ?? suggested;
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(languageName(lang)),
        actions: [TextButton(onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Skip'))],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              key: ValueKey(step),
              padding: const EdgeInsets.all(20),
              children: [
                if (step < items.length) ...[
                  Text('Optional check · ${step + 1} of ${items.length}', style: theme.titleMedium),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: step / items.length),
                  const SizedBox(height: 20),
                  Text(items[step].prompt, style: theme.headlineSmall),
                  const SizedBox(height: 16),
                  for (final (i, option) in items[step].options.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: () => answer(i == items[step].answer),
                        child: Text(option, locale: scriptLocale(lang), style: theme.titleLarge),
                      ),
                    ),
                  TextButton(onPressed: () => answer(false), child: const Text('Not sure')),
                  const Text('This only suggests a starting point. Skip to keep your current choice.'),
                ] else ...[
                  Text('Try ${paths[suggested]}', style: theme.headlineSmall),
                  const SizedBox(height: 10),
                  Text('Reading $reading/2 · Phrases $phrases/2'),
                  const SizedBox(height: 8),
                  Text(reading < 2
                      ? 'Start with the sounds and symbols that came up in the reading questions.'
                      : phrases < 2
                          ? 'You recognized both reading items. Practice familiar situations before longer sentences.'
                          : 'You recognized all four items. Try combining words in everyday sentences.'),
                  const SizedBox(height: 12),
                  Text('This short check gives no ${lang == 'ja' ? 'JLPT' : 'HSK'} rating. Your completed lessons and XP stay as they are.'),
                  const SizedBox(height: 16),
                  Text('Choose your path', style: theme.titleMedium),
                  Wrap(spacing: 8, children: [
                    for (final path in paths.entries)
                      ChoiceChip(
                        label: Text(path.value),
                        selected: path.key == selected,
                        onSelected: saving ? null : (_) => setState(() => choice = path.key),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: saving ? null : () => apply(selected),
                      child: const Text('Use this path')),
                  TextButton(onPressed: saving ? null : () => setState(() {
                    step = reading = phrases = 0;
                    choice = null;
                  }), child: const Text('Try again')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
