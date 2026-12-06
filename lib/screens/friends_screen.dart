import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../social/friend.dart';
import '../social/social_controller.dart';

/// Friends and the weekly ranking. Friends are added by a private code.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key, required this.social, this.clock = DateTime.now});

  final SocialController social;
  final DateTime Function() clock;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _code = TextEditingController();

  SocialController get _social => widget.social;

  @override
  void initState() {
    super.initState();
    if (_social.joined) _social.refresh();
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          if (_social.joined)
            ListenableBuilder(
              listenable: _social,
              builder: (context, _) => IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: _social.busy ? null : _social.refresh,
              ),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _social,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (_social.busy) const LinearProgressIndicator(),
            if (_social.error != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_social.error!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
                ),
              ),
            if (!_social.joined) _joinCard(context) else ..._joined(context),
          ],
        ),
      ),
    );
  }

  Widget _joinCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Study with friends', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Pick a name your friends will see. You get a private code to give them, and you can '
              'add theirs. Friends see your name, level, streak and XP, and nobody else does.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              maxLength: 24,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Your name', border: OutlineInputBorder()),
              onSubmitted: (_) => _join(),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _social.busy ? null : _join, child: const Text('Join')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _join() async {
    final ok = await _social.join(_name.text);
    if (ok && mounted) _toast('You are in. Share your code with a friend.');
  }

  List<Widget> _joined(BuildContext context) {
    final theme = Theme.of(context);
    final now = widget.clock();
    final sorted = _social.ranked;
    final places = ranks(sorted, now);
    final me = _social.me;
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your friend code', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Row(
                children: [
                  SelectableText(
                    _social.code ?? '',
                    style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 3),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _social.code ?? ''));
                      if (mounted) _toast('Code copied.');
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Give it to a friend so they can add you.', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add a friend', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: 'Their code', border: OutlineInputBorder()),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _social.busy ? null : _add, child: const Text('Add')),
                ],
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
        child: Text('This week', style: theme.textTheme.titleMedium),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text('Ranked by XP from Monday. It starts again every Monday.', style: theme.textTheme.bodySmall),
      ),
      if (sorted.isEmpty)
        const Padding(padding: EdgeInsets.all(16), child: Center(child: Text('Nothing to show yet.')))
      else
        for (var i = 0; i < sorted.length; i++) _row(context, sorted[i], places[i], me, now),
      if (sorted.length == 1)
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Only you so far. Add a friend with their code to compare your weeks.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
    ];
  }

  Future<void> _add() async {
    final name = await _social.addFriend(_code.text);
    if (name != null && mounted) {
      _code.clear();
      _toast('Added $name.');
    }
  }

  Widget _row(BuildContext context, Friend f, int place, Friend? me, DateTime now) {
    final theme = Theme.of(context);
    final xp = weekXp(f, now);
    final String detail;
    if (f.me || me == null) {
      detail = 'Level ${f.level} · ${f.streak > 0 ? '${f.streak}-day streak' : 'no streak'}';
    } else {
      final together = togetherStreak(me, f, now);
      final today = f.studiedOn(now) ? 'studied today' : 'not yet today';
      detail = 'Level ${f.level} · ${f.streak > 0 ? '${f.streak}-day streak' : 'no streak'} · $today'
          '${together > 0 ? ' · together $together ${together == 1 ? 'day' : 'days'}' : ''}';
    }
    return Card(
      color: f.me ? theme.colorScheme.primaryContainer : null,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Text('$place')),
        title: Text(f.me ? '${f.name} (you)' : f.name),
        subtitle: Text(detail),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$xp XP', style: theme.textTheme.titleMedium),
            if (!f.me)
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: (v) async {
                  if (v == 'remove') {
                    await _social.removeFriend(f.code);
                    if (mounted) _toast('Removed ${f.name}.');
                  }
                },
                itemBuilder: (_) => const [PopupMenuItem(value: 'remove', child: Text('Remove friend'))],
              ),
          ],
        ),
      ),
    );
  }
}
