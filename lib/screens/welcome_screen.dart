import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/stats.dart';
import 'goal_dialog.dart';
import 'locales.dart';
import 'placement_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.app, required this.onDone});
  final AppState app;
  final VoidCallback onDone;

  @override
  State<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeScreen> {
  String lang = 'ja';
  final choices = <String, String>{};
  String get path => choices[lang] ?? 'speaking';
  int goal = 30;
  bool saving = false;

  Future<void> start() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final course = widget.app.courses.firstWhere((c) => c.id == '${lang}_${path}_course');
      await widget.app.startCourse(course, goal);
      if (mounted) widget.onDone();
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not save your plan. Try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget section(String label, List<Widget> choices) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Wrap(spacing: 10, runSpacing: 6, children: choices),
        ]));
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 540),
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: const Color(0xffffeadb), borderRadius: BorderRadius.circular(24)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Expanded(
                      child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('Welcome to Moji',
                              style: TextStyle(
                                  color: Color(0xff382d49), fontWeight: FontWeight.w900, fontSize: 27)))),
                  Flexible(child: Image.asset('assets/moji.png', height: 135, alignment: Alignment.bottomRight)),
                ])),
            section('What are you learning?', [
              for (final code in ['ja', 'zh'])
                ChoiceChip(
                    label: Text(languageName(code)),
                    selected: lang == code,
                    onSelected: (_) => setState(() => lang = code))
            ]),
            section('Where would you like to start?', [
              for (final entry in startingPaths(lang).entries)
                ChoiceChip(
                    showCheckmark: false,
                    label: Text(entry.value),
                    selected: path == entry.key,
                    onSelected: (_) => setState(() => choices[lang] = entry.key)),
            ]),
            TextButton.icon(
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Find a starting point'),
              onPressed: saving ? null : () async {
                final choice = await Navigator.push<String>(context,
                    MaterialPageRoute(builder: (_) => PlacementScreen(lang: lang)));
                if (mounted && choice != null) setState(() => choices[lang] = choice);
              },
            ),
            section('Daily goal', [
              for (final xp in Stats.goalOptions)
                ChoiceChip(
                    label: Text('${goalLabel(xp)} · $xp XP'),
                    selected: goal == xp,
                    onSelected: (_) => setState(() => goal = xp)),
            ]),
            const SizedBox(height: 26),
            FilledButton(onPressed: saving ? null : start, child: const Text('See my learning path')),
            const SizedBox(height: 10),
            Text('You can switch courses and change your goal anytime.',
                textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ])),
    ))));
  }
}
