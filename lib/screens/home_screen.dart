import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../conversations/hub.dart';
import '../models/course.dart';
import '../models/deck.dart';
import '../models/story.dart';
import '../social/social_controller.dart';
import '../widgets/day_rollover.dart';
import 'browse_screen.dart';
import 'character_guide.dart';
import 'grammar_library.dart';
import '../theme/app_theme.dart';
import '../widgets/icon_label.dart';
import 'friends_screen.dart';
import 'mission_card.dart';
import 'mastery_screen.dart';
import 'focus_screen.dart';
import 'goal_dialog.dart';
import 'settings_screen.dart';
import 'lesson_screen.dart';
import 'locales.dart';
import 'progress_screen.dart';
import 'speak_screen.dart';
import 'story_screen.dart';
import 'study_screen.dart';
import 'write_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.app});

  final AppState app;
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  AppState get app => widget.app;
  int tab = 0;
  static const tabs = [
    ('Learn', Icons.route_rounded),
    ('Practice', Icons.fitness_center_rounded),
    ('Explore', Icons.explore_outlined),
    ('Review', Icons.style_outlined),
    ('Profile', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return DayRollover(
      onNewDay: app.refresh,
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.spa_rounded, color: Color(0xffef7657), size: 30),
          SizedBox(width: 7),
          Text('Moji', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 26, letterSpacing: -1))
        ]),
        actions: [
          if (app.theme != null) _ThemeMenu(theme: app.theme!),
          IconButton(
            tooltip: 'Settings and backup',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsScreen(app: app)),
            ),
          ),
          IconButton(
            tooltip: 'Your progress',
            icon: const Icon(Icons.insights),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => ProgressScreen(app: app)),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
          height: 72,
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          labelBehavior: MediaQuery.sizeOf(context).width < 360
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [for (final entry in tabs) NavigationDestination(icon: Icon(entry.$2), label: entry.$1)]),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          final now = DateTime.now();
          final lang = app.stats.lang;
          final courses = app.courses.where((c) => c.lang == lang).toList();
          final decks = app.decks.where((d) => d.lang == lang).toList();
          final next = app.nextUnit(lang);
          final speak = courses.where((c) => c.isSpeaking).toList();
          final read = courses.where((c) => !c.isSpeaking).toList();
          final lesson = [
            _LanguageSwitch(app: app),
            if (courses.isNotEmpty) _ContinueCard(app: app, next: next),
          ];
          final mission = MissionCard(app: app, now: now, practice: () => setState(() => tab = 1));
          final tools = [
            _Dashboard(app: app, now: now),
            if (decks.isNotEmpty) _MixedTile(app: app, lang: lang, now: now),
            if (app.storyFor(lang) != null) _StoryCard(app: app, story: app.storyFor(lang)!),
            if (app.social != null) _FriendsCard(social: app.social!),
          ];
          if (tab != 0) {
            final story = app.storyFor(lang);
            final mistakes = app.focusCards(lang, now, mistakesOnly: true);
            final practice = [
              for (final course in courses)
                for (final (i, unit) in course.units.indexed)
                  if (app.isUnitUnlocked(course, i) && (course.isSpeaking || _canWrite(app, unit)))
                    (course, i, unit),
            ];
            return ListView(
                key: PageStorageKey('tab-$tab-$lang'),
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  if (tab != 4) _LanguageSwitch(app: app),
                  if (tab == 1) ...[
                    _heading(context, 'Practice', 'Choose an unlocked unit to speak or write from memory.'),
                    if (mistakes.isNotEmpty)
                      _action(
                          Icons.refresh_rounded,
                          'Mistake practice',
                          '${mistakes.length} to revisit · Most missed first',
                          FocusScreen(app: app, cards: mistakes.take(5).toList())),
                    _action(
                        Icons.grid_view_rounded,
                        'Character mastery',
                        'Track ${lang == "ja" ? "kana and kanji" : "hanzi"} by review history',
                        MasteryScreen(app: app, lang: lang)),
                    for (final voice in [true, false]) ...[
                      _heading(
                          context,
                          voice ? 'Speaking' : 'Handwriting',
                          voice
                              ? 'Listen, then repeat each phrase.'
                              : 'Follow the strokes, then try on your own.'),
                      for (final (course, index, unit) in practice.where((p) => p.$1.isSpeaking == voice))
                        _action(
                            voice ? Icons.mic_rounded : Icons.draw_outlined,
                            unit.title,
                            course.title,
                            voice
                                ? SpeakScreen(app: app, course: course, unitIndex: index)
                                : WriteScreen(app: app, course: course, unitIndex: index)),
                      if (!practice.any((p) => p.$1.isSpeaking == voice))
                        const ListTile(title: Text('No matching units unlocked yet.')),
                    ],
                  ],
                  if (tab == 2) ...[
                    _heading(context, 'Explore',
                        'Visit ${lang == "ja" ? "Tokyo" : "Beijing"} through stories and conversations.'),
                    if (app.dialogues.isNotEmpty)
                      _action(
                          Icons.forum_rounded,
                          'Real conversations',
                          '${app.dialogues.where((d) => d.lang == lang && d.mastered(app.stats.dialogues)).length} of 10 mastered · Listen, reply and shadow',
                          DialogueHub(app: app, lang: lang)),
                    _action(Icons.search, 'Dictionary', 'Search and review saved cards',
                        _Dictionary(app: app, decks: decks)),
                    _action(Icons.account_tree_outlined, 'Character guide', 'Explore radicals and components',
                        const CharacterGuide()),
                    _action(Icons.menu_book_outlined, 'Grammar library', languageName(lang),
                        GrammarLibrary(lang: lang)),
                    _action(Icons.translate_rounded, 'Shared characters', 'Compare Japanese and Mandarin',
                        CharacterPairs(app: app)),
                    if (story != null) _StoryCard(app: app, story: story),
                    _heading(context, 'Phrasebook', 'Tap a phrase to hear it.'),
                    for (final course in speak)
                      for (final unit in course.units)
                        Card(
                            child: ExpansionTile(
                              key: PageStorageKey((course, unit)),
                              title: Text(unit.title), subtitle: Text(course.title), children: [
                          for (final item in unit.items)
                            ListTile(
                                leading: const Icon(Icons.volume_up_outlined),
                                title: Text(item.front, locale: scriptLocale(lang)),
                                subtitle: Text('${item.reading} · ${item.meaning}'),
                                onTap: () async {
                                  final ok = await app.speaker.speak(item.front, lang);
                                  if (!ok && context.mounted)
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Audio is unavailable on this device.')));
                                }),
                        ])),
                  ],
                  if (tab == 3) ...[
                    _heading(context, 'Review', 'Start with due cards or choose a specific deck.'),
                    _MixedTile(app: app, lang: lang, now: now),
                    _heading(
                        context, 'All flashcard decks', '${decks.length} decks · Tap the grid to browse cards.'),
                    for (final deck in decks) _DeckTile(app: app, deck: deck, now: now),
                  ],
                  if (tab == 4) ...[
                    _heading(context, 'Profile', 'Your activity across both languages'),
                    _Dashboard(app: app, now: now),
                    _action(Icons.grid_view_rounded, 'Character mastery', languageName(lang),
                        MasteryScreen(app: app, lang: lang)),
                    _action(Icons.insights, 'Your progress', 'Weekly recap, badges and course totals',
                        ProgressScreen(app: app)),
                    if (app.social != null) _FriendsCard(social: app.social!),
                    _action(Icons.settings_outlined, 'Settings and backup', 'Manage your saved progress',
                        SettingsScreen(app: app)),
                  ],
                ]);
          }
          final roadmap = [
            if (next != null) ...[
              _heading(context, 'Learning path', 'Tap a milestone to open a unit or see what unlocks it.'),
              _Milestones(app: app, course: next.course, index: next.index),
              _CourseTile(app: app, course: next.course, open: true),
            ],
          ];
          final paths = [
            if (speak.isNotEmpty) ...[
              _heading(context, 'Speak', 'Sound first. Say useful phrases and words out loud.'),
              for (final course in speak.where((c) => c != next?.course))
                _CourseTile(app: app, course: course, open: false),
            ],
            if (read.isNotEmpty) ...[
              _heading(context, 'Read', 'Characters, words and sentences. Units unlock in order.'),
              for (final course in read.where((c) => c != next?.course))
                _CourseTile(app: app, course: course, open: false),
            ],
          ];
          return LayoutBuilder(builder: (context, size) {
            final wide = size.maxWidth >= 900;
            return ListView(
              key: PageStorageKey('home-$lang'),
              padding: const EdgeInsets.only(bottom: 40),
              children: wide
                  ? [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(flex: 3, child: Column(children: [...lesson, ...roadmap, ...paths])),
                        Expanded(flex: 2, child: Column(children: [mission, ...tools])),
                      ])
                    ]
                  : [...lesson, mission, ...roadmap, ...tools, ...paths],
            );
          });
        },
      ),
    );
  }

  Widget _action(IconData icon, String title, String subtitle, Widget screen) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen))));

  Widget _heading(BuildContext context, String title, String caption) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          Text(caption, style: theme.textTheme.bodySmall),
        ]),
      ),
    );
  }
}

/// Streak, level and today's progress towards the daily goal.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.app, required this.now});

  final AppState app;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = app.stats;
    final streak = stats.currentStreak(now);
    final Widget streakLine;
    final titleStyle = theme.textTheme.titleMedium;
    if (streak == 0) {
      streakLine = Row(children: [
        const Icon(Icons.local_fire_department_rounded, color: Color(0xffed7043)),
        const SizedBox(width: 6),
        Expanded(child: Text('Start a streak today', style: titleStyle))
      ]);
    } else if (stats.activeToday(now)) {
      streakLine = IconLabel.streak(context, '$streak-day streak', style: titleStyle);
    } else if (stats.streakNeedsFreeze(now)) {
      streakLine = IconLabel.freeze(context, '$streak-day streak: a freeze covered your missed day. Study today.',
          style: titleStyle);
    } else {
      streakLine = IconLabel.streak(context, '$streak-day streak: study today to keep it', style: titleStyle);
    }
    final today = stats.xpToday(now);
    final met = stats.goalMetToday(now);
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showGoalDialog(context, app),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              streakLine,
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: Text(
                  met ? 'Daily goal reached: $today / ${stats.goal} XP' : 'Today: $today / ${stats.goal} XP',
                  style: theme.textTheme.bodyMedium,
                )),
                const Icon(Icons.edit_outlined, size: 17, semanticLabel: "Change daily goal")
              ]),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: math.min(1.0, today / stats.goal)),
              const SizedBox(height: 10),
              Text(
                'Level ${stats.level} · ${stats.xpIntoLevel}/${100} XP to the next',
                style: theme.textTheme.bodySmall,
              ),
              if (stats.freezes > 0)
                IconLabel.freeze(
                  context,
                  '${stats.freezes} streak ${stats.freezes == 1 ? 'freeze' : 'freezes'} saved',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The story for this language: how many chapters are open and what opens the next.
class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.app, required this.story});

  final AppState app;
  final Story story;

  @override
  Widget build(BuildContext context) {
    final done = app.lessonsDone(story.lang);
    final open = story.openCount(done);
    final next = story.nextClosed(done);
    final String subtitle;
    if (open == 0) {
      subtitle = 'Finish ${story.chapters.first.unlockAt - done} more lessons to open chapter 1.';
    } else if (next == null) {
      subtitle = 'All ${story.chapters.length} chapters open.';
    } else {
      final left = next.unlockAt - done;
      subtitle =
          '$open of ${story.chapters.length} chapters open · next after $left more ${left == 1 ? 'lesson' : 'lessons'}';
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.auto_stories),
        title: Text('Story: ${story.title}'),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => StoryScreen(app: app, story: story)),
        ),
      ),
    );
  }
}

/// Friends and the weekly ranking. Shown only where a friends server is set up.
class _FriendsCard extends StatelessWidget {
  const _FriendsCard({required this.social});

  final SocialController social;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: social,
      builder: (context, _) {
        final place = social.place;
        final friends = social.friends.length;
        final String subtitle;
        if (!social.joined) {
          subtitle = 'Study with friends and see a weekly ranking.';
        } else if (friends == 0) {
          subtitle = 'Add a friend with their code to compare weeks.';
        } else if (place != null) {
          subtitle = 'You are number $place this week among ${friends + 1}.';
        } else {
          subtitle = '$friends ${friends == 1 ? 'friend' : 'friends'}';
        }
        return Card(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.group),
            title: const Text('Friends'),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => FriendsScreen(social: social)),
            ),
          ),
        );
      },
    );
  }
}

/// Choose light, dark, or follow the device.
class _ThemeMenu extends StatelessWidget {
  const _ThemeMenu({required this.theme});

  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => PopupMenuButton<ThemeMode>(
        tooltip: 'Appearance',
        icon: Icon(Theme.of(context).brightness == Brightness.dark ? Icons.dark_mode : Icons.light_mode),
        initialValue: theme.mode,
        onSelected: theme.set,
        itemBuilder: (_) => const [
          PopupMenuItem(value: ThemeMode.system, child: Text('Same as device')),
          PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
          PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
        ],
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({required this.app});
  Widget _label(BuildContext context, String name, String script, String lang) =>
      Wrap(alignment: WrapAlignment.center, spacing: 6, children: [
        if (MediaQuery.sizeOf(context).width >= 390) Text(name),
        Text(script, locale: scriptLocale(lang)),
      ]);

  final AppState app;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<String>(
              value: 'ja',
              label: _label(context, 'Japanese', '日本語', 'ja'),
            ),
            ButtonSegment<String>(
              value: 'zh',
              label: _label(context, 'Mandarin', '中文', 'zh'),
            ),
          ],
          selected: {app.stats.lang},
          onSelectionChanged: (selection) => app.setLanguage(selection.first),
        ),
      ),
    );
  }
}

/// The next unit to do, so you never have to hunt for your place.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.app, required this.next});

  final AppState app;
  final ({Course course, int index})? next;

  @override
  Widget build(BuildContext context) {
    final target = next;
    if (target == null) {
      return Card(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: const ListTile(
          leading: Icon(Icons.celebration),
          title: Text('Every unit finished'),
          subtitle: Text('Keep your cards fresh with mixed review.'),
        ),
      );
    }
    final unit = target.course.units[target.index];
    final course = target.course;
    final speaking = course.isSpeaking;
    final writing = !speaking && _canWrite(app, unit);
    void launch(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      color: const Color(0xffffeadb),
      child: LayoutBuilder(builder: (context, size) {
        final artWidth = math.min(268.0, size.maxWidth * .43);
        return Stack(fit: StackFit.passthrough, children: [
          Positioned(
              bottom: 0,
              right: 0,
              child: Image.asset('assets/moji.png', width: artWidth, excludeFromSemantics: true)),
          Padding(
              padding: const EdgeInsets.all(22),
              child: DefaultTextStyle(
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(color: const Color(0xff382d49), fontSize: 15, height: 1.35),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('UP NEXT   /   ${course.title.toUpperCase()}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, letterSpacing: 1, fontSize: 12, color: Color(0xff914128))),
                  const SizedBox(height: 12),
                  Padding(
                      padding: EdgeInsets.only(right: artWidth - 18),
                      child: Text('Unit ${target.index + 1}: ${unit.title}',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: size.maxWidth < 450 ? 22 : 30,
                              height: 1.12,
                              letterSpacing: -.7))),
                  const SizedBox(height: 12),
                  SizedBox(
                      width: size.maxWidth - artWidth - 26,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (unit.intro.isNotEmpty)
                          Text(unit.intro.first, maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 18),
                        FilledButton(
                            onPressed: () =>
                                launch(LessonScreen(app: app, course: course, unitIndex: target.index)),
                            style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xff5142aa),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 18)),
                            child: const Wrap(
                                spacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [Text('Continue'), Icon(Icons.arrow_forward_rounded, size: 18)])),
                        if (speaking || writing)
                          TextButton.icon(
                              style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xff443682),
                                  padding: const EdgeInsets.symmetric(horizontal: 4)),
                              onPressed: () => launch(speaking
                                  ? SpeakScreen(app: app, course: course, unitIndex: target.index)
                                  : WriteScreen(app: app, course: course, unitIndex: target.index)),
                              icon: Icon(speaking ? Icons.mic_rounded : Icons.edit_rounded, size: 19),
                              label: Text(speaking ? 'Say it aloud' : 'Write it')),
                      ])),
                ]),
              ))
        ]);
      }),
    );
  }
}

bool _canWrite(AppState app, LessonUnit unit) => unit.items.any(
      (item) => item.front.runes.every((r) => app.strokes.has(String.fromCharCode(r))),
    );

/// One course: its progress, and its units when opened.
class _Milestones extends StatelessWidget {
  const _Milestones({required this.app, required this.course, required this.index});
  final AppState app;
  final Course course;
  final int index;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final start = (index ~/ 4) * 4;
    final stop = math.min(start + 4, course.units.length);
    return Card(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        color: scheme.primaryContainer,
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(children: [
                Expanded(
                    child: Text('Stage ${start ~/ 4 + 1} of ${(course.units.length / 4).ceil()}',
                        style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer))),
                Text('${app.unitsDoneIn(course)}/${course.units.length} units',
                    style: TextStyle(color: scheme.onPrimaryContainer))
              ]),
              const SizedBox(height: 10),
              Row(children: [
                for (int i = start; i < stop; i++) ...[
                  if (i != start)
                    Expanded(
                        child: Container(
                            height: 3,
                            color: app.isUnitDone(course, i - 1) ? scheme.primary : scheme.outlineVariant)),
                  IconButton.filled(
                      tooltip: 'Unit ${i + 1} · ${course.units[i].title}',
                      style: IconButton.styleFrom(
                          backgroundColor: i == index ? scheme.primary : scheme.surface,
                          foregroundColor: i == index ? scheme.onPrimary : scheme.onSurface),
                      onPressed: () => _openUnit(context, app, course, i),
                      icon: Icon(
                          app.isUnitDone(course, i)
                              ? Icons.check
                              : i == index
                                  ? Icons.play_arrow
                                  : Icons.lock_outline,
                          size: 22)),
                ],
                const Spacer(),
                Icon(stop == course.units.length ? Icons.emoji_events_rounded : Icons.flag,
                    color: scheme.onPrimaryContainer),
              ])
            ])));
  }
}

void _openUnit(BuildContext context, AppState app, Course course, int i) {
  if (!app.isUnitUnlocked(course, i)) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Finish ${course.units[i - 1].title} to unlock this unit.')));
    return;
  }
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => LessonScreen(app: app, course: course, unitIndex: i)));
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.app, required this.course, required this.open});

  final AppState app;
  final Course course;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = app.unitsDoneIn(course);
    final total = course.units.length;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey<String>('course:${course.id}:$open'),
        initiallyExpanded: open,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            child: Icon(course.isSpeaking ? Icons.graphic_eq_rounded : Icons.menu_book_rounded)),
        title: Text(course.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(done == total && total > 0 ? 'All $total units finished' : '$done of $total units',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: total == 0 ? 0 : done / total),
            ],
          ),
        ),
        children: [
          if (course.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(course.description, style: theme.textTheme.bodySmall),
              ),
            ),
          for (var i = 0; i < total; i++) _UnitTile(app: app, course: course, unitIndex: i),
          if (total > 0)
            Material(
                color: theme.colorScheme.primaryContainer,
                child: ListTile(
                  leading: Icon(Icons.emoji_events_outlined, color: theme.colorScheme.onPrimaryContainer),
                  title: Text(
                      done == total
                          ? 'Course complete'
                          : '${total - done} ${total - done == 1 ? "unit" : "units"} to finish this course',
                      style: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => ProgressScreen(app: app))),
                  trailing: const Icon(Icons.insights),
                )),
        ],
      ),
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({required this.app, required this.course, required this.unitIndex});

  final AppState app;
  final Course course;
  final int unitIndex;

  @override
  Widget build(BuildContext context) {
    final unit = course.units[unitIndex];
    final done = app.isUnitDone(course, unitIndex);
    final unlocked = app.isUnitUnlocked(course, unitIndex);
    final canWrite = _canWrite(app, unit);
    final scheme = Theme.of(context).colorScheme;
    final color = done
        ? successColor(context)
        : unlocked
            ? scheme.primary
            : scheme.outline;
    final current = unlocked && !done;
    return Stack(children: [
      Positioned(
          left: 34,
          top: unitIndex == 0 ? 36 : 0,
          bottom: unitIndex == course.units.length - 1 ? 36 : 0,
          child: Container(width: 4, color: done ? color : scheme.surfaceContainerHighest)),
      Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
                backgroundColor: color,
                foregroundColor: done || unlocked
                    ? (done
                        ? (scheme.brightness == Brightness.dark ? Colors.black : Colors.white)
                        : scheme.onPrimary)
                    : scheme.surface,
                child: Icon(
                    done
                        ? Icons.check_rounded
                        : unlocked
                            ? Icons.play_arrow_rounded
                            : Icons.lock_outline,
                    size: 21)),
            title: Text('${unitIndex + 1}. ${unit.title}',
                style: TextStyle(
                    fontWeight: current ? FontWeight.w800 : FontWeight.w500, color: current ? color : null)),
            subtitle: Text(
              course.isSpeaking
                  ? unit.items.map((i) => i.reading).join(' · ')
                  : unit.items.map((i) => i.front).join('  '),
              locale: scriptLocale(course.lang),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (done && MediaQuery.sizeOf(context).width >= 400) const Text('Redo'),
                if (unlocked && course.isSpeaking)
                  IconButton(
                    tooltip: 'Say these aloud',
                    icon: const Icon(Icons.mic),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SpeakScreen(app: app, course: course, unitIndex: unitIndex),
                        ),
                      );
                    },
                  ),
                if (unlocked && !course.isSpeaking && canWrite)
                  IconButton(
                    tooltip: 'Learn to write these',
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WriteScreen(app: app, course: course, unitIndex: unitIndex),
                        ),
                      );
                    },
                  ),
              ],
            ),
            onTap: () => _openUnit(context, app, course, unitIndex),
          )),
    ]);
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({required this.app, required this.deck, required this.now});

  final AppState app;
  final Deck deck;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final due = app.dueCount(deck, now);
    final fresh = app.newCount(deck);
    final learned = deck.cards.length - fresh;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(deck.title),
        subtitle: Text('$due due · $fresh new · $learned/${deck.cards.length} seen'),
        trailing: IconButton(
          tooltip: 'Browse all',
          icon: const Icon(Icons.grid_view),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BrowseScreen(app: app, deck: deck),
              ),
            );
          },
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => StudyScreen(app: app, deck: deck),
            ),
          );
        },
      ),
    );
  }
}

/// Opens a session that mixes the cards that need the most work from every deck of a language.
class _MixedTile extends StatelessWidget {
  const _MixedTile({required this.app, required this.lang, required this.now});

  final AppState app;
  final String lang;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final due = app.mixedDueCount(lang, now);
    final weak = app.weakCards(lang, now).length;
    final String subtitle;
    if (due > 0) {
      subtitle = '$due due across all decks, the ones you forget most first';
    } else if (weak > 0) {
      subtitle = 'Nothing due. Practise the $weak cards you forget most';
    } else {
      subtitle = 'Nothing due yet. Finish a lesson to start';
    }
    // Nothing to review: a quiet card with readable text, not a faded-out one. Disabled colours on
    // the tinted card fall well below 4.5:1.
    final ready = due > 0 || weak > 0;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: ready ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      child: ListTile(
        leading: const Icon(Icons.shuffle),
        title: const Text('Mixed review'),
        subtitle: Text(subtitle),
        textColor: ready ? null : scheme.onSurfaceVariant,
        iconColor: ready ? null : scheme.onSurfaceVariant,
        onTap: ready
            ? () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StudyScreen(app: app, mixedLang: lang, practiceMore: due == 0),
                  ),
                );
              }
            : null,
      ),
    );
  }
}

class _Dictionary extends StatefulWidget {
  const _Dictionary({required this.app, required this.decks});

  final AppState app;

  final List<Deck> decks;

  @override
  State<_Dictionary> createState() => _DictionaryState();
}

class _DictionaryState extends State<_Dictionary> {
  bool savedOnly = false;
  bool saving = false;

  Future<void> toggle(Deck deck, StudyCard card) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await widget.app.toggleBookmark(deck, card);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not update saved cards. Try again.')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String query = '';

  @override
  Widget build(BuildContext context) {
    final saved = widget.app.stats.bookmarks;
    final exact = <(Deck, StudyCard)>[];
    final partial = <(Deck, StudyCard)>[];
    if (savedOnly || query.isNotEmpty) {
      for (final deck in widget.decks) {
        for (final card in deck.cards) {
          if (savedOnly && !saved.contains(deck.keyFor(card))) continue;
          final fields = [card.front, card.reading, card.meaning].map((s) => s.toLowerCase());
          if (fields.contains(query)) {
            exact.add((deck, card));
          } else if (fields.any((field) => field.contains(query))) {
            partial.add((deck, card));
          }
        }
      }
    }
    final results = [...exact, ...partial];
    return Scaffold(
      appBar: AppBar(title: Text(savedOnly ? 'Saved cards' : 'Dictionary'), actions: [
        TextButton.icon(
          onPressed: () {
            FocusScope.of(context).unfocus();
            setState(() {
              savedOnly = !savedOnly;
              query = '';
            });
          },
          icon: Icon(savedOnly ? Icons.search : Icons.bookmark),
          label: Text(savedOnly ? 'Search' : 'Saved'),
        ),
      ]),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: ValueKey(savedOnly),
              autofocus: !savedOnly,
              decoration: const InputDecoration(
                labelText: 'Script, reading or meaning',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => query = value.trim().toLowerCase()),
            ),
          ),
          if (savedOnly && results.isNotEmpty)
            FilledButton.icon(
              icon: const Icon(Icons.style_outlined),
              label: Text('Review saved (${results.length})'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _SavedReview(cards: results),
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? Center(child: Text(savedOnly
                    ? (query.isEmpty ? 'No saved cards in this language' : 'No matching saved cards')
                    : (query.isEmpty ? 'Search your decks' : 'No matches in these decks')))
                : ListView.builder(
                    key: ValueKey(query),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final (deck, card) = results[index];
                      final marked = saved.contains(deck.keyFor(card));
                      return ListTile(
                        trailing: IconButton(
                          tooltip: marked ? 'Remove bookmark' : 'Save card',
                          icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
                          onPressed: saving ? null : () => toggle(deck, card),
                        ),
                        title: Text(card.front, locale: scriptLocale(deck.lang)),
                        subtitle: Text([card.reading, card.meaning, deck.title]
                            .where((part) => part.isNotEmpty)
                            .join(' · ')),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}

class _SavedReview extends StatefulWidget {
  const _SavedReview({required this.cards});
  final List<(Deck, StudyCard)> cards;

  @override
  State<_SavedReview> createState() => _SavedReviewState();
}

class _SavedReviewState extends State<_SavedReview> {
  int index = 0;
  bool revealed = false;

  @override
  Widget build(BuildContext context) {
    final (deck, card) = widget.cards[index];
    final last = index + 1 == widget.cards.length;
    return AlertDialog(
      scrollable: true,
      title: Text('Saved · ${index + 1} of ${widget.cards.length}'),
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
