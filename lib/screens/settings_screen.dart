import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../backup/backup.dart';
import '../backup/backup_log.dart';
import '../platform/file_transfer.dart';
import '../platform/install_service.dart';

/// Putting Moji on the home screen, and saving or restoring progress.
class SettingsScreen extends StatefulWidget {
  SettingsScreen({
    super.key,
    required this.app,
    FileTransfer? files,
    InstallService? install,
    BackupLog? log,
    this.clock = DateTime.now,
  })  : files = files ?? FileTransfer(),
        install = install ?? InstallService(),
        log = log ?? SharedPrefsBackupLog();

  final AppState app;
  final FileTransfer files;
  final InstallService install;
  final BackupLog log;
  final DateTime Function() clock;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  DateTime? _lastBackup;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.log.lastBackup().then((at) {
      if (mounted) setState(() => _lastBackup = at);
    });
  }

  void _toast(String text, {SnackBarAction? action, Duration? duration}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action, duration: duration ?? const Duration(seconds: 4)));
  }

  String _date(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _backedUp() async {
    final now = widget.clock();
    await widget.log.markBackedUp(now);
    if (mounted) setState(() => _lastBackup = now);
  }

  Future<void> _saveFile() async {
    final now = widget.clock();
    try {
      await widget.files.save(BackupData.fileName(now), widget.app.snapshot().encode(now));
      await _backedUp();
      _toast('Backup saved. Keep the file somewhere safe.');
    } catch (_) {
      _toast('The browser would not save the file. Try Copy backup text instead.');
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.app.snapshot().encode(widget.clock())));
    await _backedUp();
    _toast('Backup copied. Paste it into a note or message to yourself.');
  }

  Future<void> _restoreFromFile() async {
    final String? text;
    try {
      text = await widget.files.pick();
    } catch (_) {
      _toast('The browser would not open the file.');
      return;
    }
    if (text == null) return;
    await _restore(text);
  }

  Future<void> _restoreFromPaste() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paste backup text'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Paste the backup here'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Continue')),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    await _restore(text);
  }

  Future<void> _restore(String text) async {
    final BackupData data;
    try {
      data = BackupData.decode(text);
    } on BackupException catch (e) {
      _toast(e.message);
      return;
    }
    final now = widget.app.snapshot();
    final made = data.exportedAt == null ? '' : ' (saved ${_date(data.exportedAt!.toLocal())})';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace progress on this device?'),
        content: Text(
          'On this device now: ${now.summary}.\n\n'
          'In the backup$made: ${data.summary}.\n\n'
          '${data.isEmpty ? 'This backup is empty, so restoring it clears your progress. ' : ''}'
          'Restoring replaces what is on this device. You can undo it right after.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Replace')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final previous = await widget.app.restore(data);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(
      'Restored: ${data.summary}.',
      duration: const Duration(seconds: 12),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async {
          await widget.app.restore(previous);
          if (mounted) _toast('Back to how it was.');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final files = widget.files;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (_busy) const LinearProgressIndicator(),
          ListenableBuilder(listenable: widget.install, builder: (context, _) => _installCard(theme)),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Back up your progress', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Your progress is kept only in this browser. Clearing site data, or using another device, '
                    'starts you from zero. Save a backup file and keep it somewhere safe.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _lastBackup == null ? 'No backup made yet.' : 'Last backup: ${_date(_lastBackup!)}.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (files.supported)
                        FilledButton.icon(
                          onPressed: _saveFile,
                          icon: const Icon(Icons.download),
                          label: const Text('Save backup file'),
                        ),
                      OutlinedButton.icon(
                        onPressed: _copy,
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy backup text'),
                      ),
                    ],
                  ),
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
                  Text('Restore from a backup', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Use this on a new device or after clearing the browser. It shows what will change and '
                    'asks first. Friends are not part of a backup: join again and add your friends\' codes.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (files.supported)
                        FilledButton.tonalIcon(
                          onPressed: _restoreFromFile,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Restore from file'),
                        ),
                      OutlinedButton.icon(
                        onPressed: _restoreFromPaste,
                        icon: const Icon(Icons.content_paste),
                        label: const Text('Paste backup text'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _installCard(ThemeData theme) {
    final install = widget.install;
    final Widget body;
    if (install.installed) {
      body = Row(children: [
        Icon(Icons.check_circle, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        const Expanded(child: Text('Moji is installed on this device and works without a connection.')),
      ]);
    } else if (install.canPrompt) {
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Add Moji to your home screen or desktop. It opens in its own window and works without a connection.'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () async {
            final accepted = await install.prompt();
            if (!accepted && mounted) _toast('Not installed. You can still do it from your browser\'s menu.');
          },
          icon: const Icon(Icons.install_mobile),
          label: const Text('Install app'),
        ),
      ]);
    } else if (install.needsManualSteps) {
      body = const Text(
        'To install on iPhone or iPad: tap the Share button in Safari, then Add to Home Screen. '
        'It then opens like an app and works without a connection.',
      );
    } else {
      body = const Text(
        'To install, open your browser\'s menu and choose Install app or Add to Home Screen. '
        'Chrome and Edge also show an install icon in the address bar. Once the app has loaded here, '
        'it works without a connection.',
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Install Moji', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            body,
          ],
        ),
      ),
    );
  }
}
