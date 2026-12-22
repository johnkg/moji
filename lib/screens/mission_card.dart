import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models/quests.dart';
import '../widgets/rewards.dart';
import 'focus_screen.dart';
import 'lesson_screen.dart';
import 'study_screen.dart';

class MissionCard extends StatelessWidget {
  const MissionCard({super.key, required this.app, required this.now, required this.practice});
  final AppState app;
  final DateTime now;
  final VoidCallback practice;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lang = app.stats.lang;
    final q = app.stats.questsAt(now);
    final next = app.nextUnit(lang);
    final due = app.mixedDueCount(lang, now);
    final focus = app.focusCards(lang, now);
    final errors = app.focusCards(lang, now, mistakesOnly: true);
    void open(Widget screen) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
    void lesson() {
      if (next != null) {
        open(LessonScreen(app: app, course: next.course, unitIndex: next.index));
      } else {
        open(LessonScreen(app: app, course: app.courses.firstWhere((c) => c.lang == lang), unitIndex: 0));
      }
    }

    void recall() {
      if (errors.isNotEmpty) {
        open(FocusScreen(app: app, cards: focus.take(5).toList()));
      } else if (due > 0) {
        open(StudyScreen(app: app, mixedLang: lang));
      } else if (focus.isNotEmpty) {
        open(FocusScreen(app: app, cards: focus.take(5).toList()));
      } else {
        open(StudyScreen(app: app, deck: app.decks.firstWhere((d) => d.lang == lang)));
      }
    }

    final review = (q.recalls >= Quests.target, 'Recall 3 cards · ${q.recalls}/3', recall);
    final learn = (q.lesson, 'Finish a lesson', lesson);
    final startWithReview = !review.$1 && (q.lesson || errors.isNotEmpty || due > 0);
    final tasks = [
      if (startWithReview) review,
      learn,
      if (!startWithReview) review,
      (q.skill, 'Say a phrase or write a character', practice),
    ];
    final hint = startWithReview
        ? errors.isNotEmpty
            ? 'Revisit ${errors.first.card.front}'
            : due > 0
                ? '$due cards due'
                : 'Recall ${Quests.target - q.recalls} more'
        : next != null
            ? 'Study ${next.course.units[next.index].title}'
            : 'Refresh a past lesson';
    return Card(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          key: PageStorageKey('missions-$lang'),
          leading: CircleAvatar(
              backgroundColor: scheme.tertiaryContainer,
              child: Icon(q.claimed ? Icons.emoji_events : Icons.flag_rounded, color: scheme.onTertiaryContainer)),
          title: Text('Daily missions · ${q.completed}/3', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
              q.claimed
                  ? 'Bonus earned · +10 XP'
                  : q.ready
                      ? 'Claim your 10 XP bonus'
                      : hint,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          children: [
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Complete any two across both languages for 10 bonus XP.')),
            for (final (done, title, action) in tasks)
              ListTile(
                  leading: Icon(done ? Icons.check_circle : Icons.circle_outlined, color: scheme.primary),
                  title: Text(title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: action),
            if (q.ready)
              Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.icon(
                      icon: const Icon(Icons.redeem),
                      label: const Text('Claim +10 XP'),
                      onPressed: () async {
                        final awarded = await app.claimBonus(DateTime.now());
                        if (!awarded || !context.mounted) return;
                        final goal = app.takeGoalMet();
                        final badges = app.takeNewBadges();
                        showDialog<void>(
                            context: context,
                            builder: (dialog) => AlertDialog(
                                    title: const Text('Daily bonus · +10 XP'),
                                    content:
                                        SingleChildScrollView(child: RewardsBanner(goalMet: goal, badges: badges)),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Done'))
                                    ]));
                      })),
          ],
        ));
  }
}
