import 'package:flutter/material.dart';
import '../app_state.dart';
import '../screens/locales.dart';
import 'session.dart';

class DialogueHub extends StatelessWidget {
  const DialogueHub({super.key, required this.app, required this.lang});
  final AppState app;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final scenes = app.dialogues.where((d) => d.lang == lang).toList();
    final theme = Theme.of(context);
    return Scaffold(
        appBar: AppBar(title: const Text('Real conversations')),
        body: ListenableBuilder(
            listenable: app,
            builder: (context, _) {
              final saved = app.stats.dialogues;
              final count = scenes.where((d) => d.mastered(saved)).length;
              return Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: ListView(padding: const EdgeInsets.all(12), children: [
                        Card(
                            color: theme.colorScheme.primaryContainer,
                            child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('${languageName(lang)} · $count of ${scenes.length} mastered',
                                      style: theme.textTheme.titleLarge?.copyWith(
                                          color: theme.colorScheme.onPrimaryContainer,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 12),
                                  LinearProgressIndicator(
                                      backgroundColor: theme.colorScheme.surface,
                                      value: scenes.isEmpty ? 0 : count / scenes.length),
                                  const SizedBox(height: 12),
                                  Text(
                                      'Reach both endings and get the listening question right on your first try without the transcript. You can replay any scene.',
                                      style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
                                ]))),
                        for (final (i, scene) in scenes.indexed)
                          Card(
                              child: ListTile(
                            leading: CircleAvatar(
                                child: scene.mastered(saved) ? const Icon(Icons.check) : Text('${i + 1}')),
                            title: Text(scene.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                [
                                  '${scene.name} · ${scene.endings(saved)}/2 endings',
                                  if (saved.contains(scene.listening)) 'Listening ✓',
                                  if (saved.contains(scene.spoken)) 'Speaking ✓'
                                ].join('  '),
                                locale: scriptLocale(lang)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) => ConversationScreen(app: app, scene: scene))),
                          )),
                      ])));
            }));
  }
}

class CharacterPairs extends StatelessWidget {
  const CharacterPairs({super.key, required this.app});
  final AppState app;

  static const pairs = [
    ('Mountain', '山', 'yama', '山', 'shān'),
    ('Water', '水', 'mizu', '水', 'shuǐ'),
    ('Person', '人', 'hito', '人', 'rén'),
    ('Fire', '火', 'hi', '火', 'huǒ'),
    ('Moon', '月', 'tsuki', '月', 'yuè'),
    ('Tree', '木', 'ki', '木', 'mù'),
    ('River', '川', 'kawa', '川', 'chuān'),
    ('Rain', '雨', 'ame', '雨', 'yǔ'),
    ('Fish', '魚', 'sakana', '鱼', 'yú'),
    ('Horse', '馬', 'uma', '马', 'mǎ'),
    ('Book', '本', 'hon', '书', 'shū'),
    ('Train station', '駅', 'eki', '站', 'zhàn'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget word(String lang, String text, String reading) => Expanded(
        child: TextButton(
            onPressed: () async {
              if (!await app.speaker.speak(text, lang) && context.mounted)
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Audio unavailable.')));
            },
            child: Column(children: [
              Text(text, locale: scriptLocale(lang), style: Theme.of(context).textTheme.headlineMedium),
              Text('${languageName(lang)} · $reading', textAlign: TextAlign.center),
            ])));
    return Scaffold(
        appBar: AppBar(title: const Text('Shared characters')),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  const Text(
                      'Compare common readings, simplified forms and words that use different characters. Tap either side to listen. Readings can change in compounds.'),
                  for (final (meaning, ja, jr, zh, zr) in pairs)
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(children: [
                              Text(meaning, style: Theme.of(context).textTheme.titleMedium),
                              Row(children: [
                                word('ja', ja, jr),
                                Icon(ja == zh ? Icons.link : Icons.compare_arrows),
                                word('zh', zh, zr)
                              ]),
                            ]))),
                  const Card(
                      child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                              'Watch out for 手紙. In Japanese, tegami means a letter. In Mandarin, 手纸 (shǒuzhǐ) means toilet paper.'))),
                ]))));
  }
}
