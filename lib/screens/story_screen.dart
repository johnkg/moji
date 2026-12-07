import '../widgets/title_text.dart';
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/story.dart';
import 'locales.dart';

/// The chapters of a story. A chapter opens once enough lessons are finished.
class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key, required this.app, required this.story});

  final AppState app;
  final Story story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: TitleText(story.title)),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          final done = app.lessonsDone(story.lang);
          final open = story.openCount(done);
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: Text(story.intro, style: theme.textTheme.bodyMedium),
              ),
              LinearProgressIndicator(value: open / story.chapters.length),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
                child: Text(
                  '$open of ${story.chapters.length} chapters open · $done lessons finished',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              for (var i = 0; i < story.chapters.length; i++)
                _ChapterTile(app: app, story: story, index: i, lessonsDone: done),
            ],
          );
        },
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.app, required this.story, required this.index, required this.lessonsDone});

  final AppState app;
  final Story story;
  final int index;
  final int lessonsDone;

  @override
  Widget build(BuildContext context) {
    final chapter = story.chapters[index];
    final open = story.isOpen(chapter, lessonsDone);
    final theme = Theme.of(context);
    final left = chapter.unlockAt - lessonsDone;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        enabled: open,
        leading: Icon(open ? Icons.auto_stories : Icons.lock, color: open ? theme.colorScheme.primary : null),
        title: Text('${index + 1}. ${chapter.title}'),
        subtitle: Text(open ? chapter.scene : 'Finish $left more ${left == 1 ? 'lesson' : 'lessons'} to open this chapter.',
            maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: open
            ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ChapterScreen(app: app, story: story, index: index)),
                )
            : null,
      ),
    );
  }
}

/// One chapter: the scene, then the lines. Tap a line to hear it.
class ChapterScreen extends StatefulWidget {
  const ChapterScreen({super.key, required this.app, required this.story, required this.index});

  final AppState app;
  final Story story;
  final int index;

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  bool _hideMeanings = false;
  final Set<int> _revealed = {};

  StoryChapter get _chapter => widget.story.chapters[widget.index];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = widget.story.lang;
    final hasNext = widget.index + 1 < widget.story.chapters.length;
    return Scaffold(
      appBar: AppBar(title: TitleText('${widget.index + 1}. ${_chapter.title}')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(_chapter.scene, style: theme.textTheme.bodyLarge),
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: const Text('Hide the English'),
            subtitle: const Text('Read and listen first. Tap a line to see what it means.'),
            value: _hideMeanings,
            onChanged: (v) => setState(() {
              _hideMeanings = v;
              _revealed.clear();
            }),
          ),
          for (var i = 0; i < _chapter.lines.length; i++) _line(context, lang, i, _chapter.lines[i]),
          const SizedBox(height: 12),
          if (hasNext)
            Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                'The next chapter opens as you finish more lessons.',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(4),
              child: Text('The end. Well done.', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String lang, int i, StoryLine line) {
    final theme = Theme.of(context);
    final showMeaning = !_hideMeanings || _revealed.contains(i);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          widget.app.speaker.speak(line.native, lang);
          if (_hideMeanings) setState(() => _revealed.add(i));
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.who, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
                    const SizedBox(height: 2),
                    Text(line.native, locale: scriptLocale(lang), style: theme.textTheme.titleLarge),
                    Text(line.reading, style: theme.textTheme.bodyMedium),
                    if (showMeaning) Text(line.meaning, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.volume_up, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
