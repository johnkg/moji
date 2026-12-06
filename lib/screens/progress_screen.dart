import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/badges.dart';
import 'goal_dialog.dart';
import 'locales.dart';
import 'recap_screen.dart';

/// Totals, the last week, what to work on, and badges.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your progress')),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          final now = DateTime.now();
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _Summary(app: app, now: now),
              _RecapEntry(app: app, now: now),
              _Week(app: app, now: now),
              for (final lang in const ['ja', 'zh']) _LanguageCard(app: app, lang: lang, now: now),
              _WeakCards(app: app),
              _Badges(app: app),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

Widget _heading(BuildContext context, String text) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// A link to the weekly recap, with the week in one line.
class _RecapEntry extends StatelessWidget {
  const _RecapEntry({required this.app, required this.now});

  final AppState app;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final recap = app.stats.recap(now);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_view_week),
        title: const Text('Your week'),
        subtitle: Text('${recap.xp} XP · ${recap.activeDays} of 7 days'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => RecapScreen(app: app)),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.app, required this.now});

  final AppState app;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final stats = app.stats;
    final theme = Theme.of(context);
    Widget block(String big, String small) => Expanded(
          child: Column(
            children: [
              Text(big, style: theme.textTheme.headlineSmall),
              Text(small, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                block('${stats.level}', 'Level\n${stats.xp} XP in total'),
                block('${stats.currentStreak(now)}', 'Day streak\nbest ${stats.bestStreak}'),
                block('${stats.goalDays}', 'Days goal\nreached'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Daily goal: ${stats.goal} XP (${goalLabel(stats.goal)})',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => showGoalDialog(context, app),
                  child: const Text('Change'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({required this.app, required this.now});

  final AppState app;
  final DateTime now;

  static const List<String> _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = app.stats.lastDays(7, now);
    final goal = app.stats.goal;
    final top = math.max(goal, days.fold<int>(1, (m, e) => math.max(m, e.value)));
    const barArea = 90.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last 7 days', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Bars show XP. A full-colour bar means you reached your goal.',
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in days)
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${day.value}', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 2),
                        SizedBox(
                          height: barArea,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 22,
                              height: day.value == 0 ? 3 : barArea * day.value / top,
                              decoration: BoxDecoration(
                                color: day.value >= goal
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.primary.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(_letters[day.key.weekday - 1], style: theme.textTheme.labelMedium),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.app, required this.lang, required this.now});

  final AppState app;
  final String lang;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final summary = app.summaryFor(lang, now);
    if (summary.unitsTotal == 0 && summary.cardsTotal == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final courses = app.courses.where((c) => c.lang == lang).toList();

    Widget bar(String label, int done, int total) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label: $done of $total', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: total == 0 ? 0 : done / total),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(languageName(lang), style: theme.textTheme.titleMedium),
            bar('Lessons finished', summary.unitsDone, summary.unitsTotal),
            bar('Flashcards learned', summary.cardsLearned, summary.cardsTotal),
            const SizedBox(height: 8),
            Text(
              '${summary.cardsMature} well known (a three-week gap or more) · ${summary.cardsDue} due now',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              title: const Text('Courses'),
              children: [
                for (final course in courses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${course.title}: ${app.unitsDoneIn(course)} of ${course.units.length}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        LinearProgressIndicator(
                          value: course.units.isEmpty
                              ? 0
                              : app.unitsDoneIn(course) / course.units.length,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeakCards extends StatelessWidget {
  const _WeakCards({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final weak = app.weakestCards();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(context, 'Cards to work on'),
        if (weak.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'No forgotten cards yet. Cards you answer Again on will show up here.',
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (final item in weak)
                  ListTile(
                    dense: true,
                    title: Text(
                      item.card.front,
                      locale: scriptLocale(item.deck.lang),
                      style: const TextStyle(fontSize: 22),
                    ),
                    subtitle: Text(
                      item.card.meaning.isEmpty
                          ? item.card.reading
                          : '${item.card.reading} · ${item.card.meaning}',
                    ),
                    trailing: Text('forgotten ${app.progress[item.deck.keyFor(item.card)]!.lapses}×'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final all = buildBadges(app.courses);
    final earned = app.stats.badges;
    final sorted = [
      ...all.where((b) => earned.contains(b.id)),
      ...all.where((b) => !earned.contains(b.id)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(context, 'Badges: ${all.where((b) => earned.contains(b.id)).length} of ${all.length}'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final badge in sorted) _BadgeTile(badge: badge, earned: earned.contains(badge.id))],
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.earned});

  final BadgeDef badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 92,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(badge.title),
            content: Text('${badge.description}\n\n${earned ? 'Earned.' : 'Not earned yet.'}'),
            actions: [
              TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Close')),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: earned ? scheme.tertiaryContainer : scheme.surfaceContainerHighest,
                child: Icon(
                  badge.icon,
                  color: earned ? scheme.onTertiaryContainer : scheme.outline,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: earned ? null : scheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
