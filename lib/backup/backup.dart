import 'dart:convert';

import '../models/stats.dart';
import '../srs/scheduler.dart';

/// Something wrong with a backup, in words fit to show.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything that is the learner's own: flashcard progress, finished lessons and stats.
/// The friends identity and the theme are not in it: the first is a secret that stays on its
/// device, and the second is a preference.
class BackupData {
  const BackupData({required this.progress, required this.units, required this.stats, this.exportedAt});

  static const String kind = 'moji-backup';
  static const int version = 1;

  final Map<String, CardState> progress;
  final Set<String> units;
  final Stats stats;
  final DateTime? exportedAt;

  int get cards => progress.length;
  int get lessons => units.length;
  bool get isEmpty => progress.isEmpty && units.isEmpty && stats.xp == 0 && stats.dialogues.isEmpty && stats.bookmarks.isEmpty && stats.customDecks.isEmpty;

  /// One line saying what is in it, for a confirmation.
  String get summary => 'level ${stats.level}, ${stats.xp} XP, $lessons ${lessons == 1 ? 'lesson' : 'lessons'}, '
      '$cards ${cards == 1 ? 'flashcard' : 'flashcards'}, ${stats.streak}-day streak'
      '${stats.bookmarks.isEmpty ? '' : ', ${stats.bookmarks.length} saved'}'
      '${stats.customDecks.isEmpty ? '' : ', ${stats.customDecks.length} custom deck(s)'}';

  String encode(DateTime now) => const JsonEncoder.withIndent(' ').convert({
        'kind': kind,
        'version': version,
        'exported': now.toUtc().toIso8601String(),
        'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
        'units': (units.toList()..sort()),
        'stats': stats.toJson(),
      });

  /// A file name for a backup made at [now], such as moji-backup-2026-12-07.json.
  static String fileName(DateTime now) => 'moji-backup-${Stats.dayKey(now)}.json';

  /// Reads a backup, checking it all before anything is changed.
  factory BackupData.decode(String text) {
    final Object? raw;
    try {
      raw = jsonDecode(text);
    } on FormatException {
      throw const BackupException('That is not a Moji backup. It is not readable text.');
    }
    if (raw is! Map<String, dynamic> || raw['kind'] != kind) {
      throw const BackupException('That is not a Moji backup file.');
    }
    final v = raw['version'];
    if (v is! int || v < 1) throw const BackupException('This backup has no usable version number.');
    if (v > version) {
      throw const BackupException(
          'This backup was made by a newer version of Moji. Update the app and try again.');
    }
    try {
      final progress = {
        for (final e in (raw['progress'] as Map<String, dynamic>).entries)
          e.key: CardState.fromJson(e.value as Map<String, dynamic>),
      };
      final units = (raw['units'] as List<dynamic>).cast<String>().toSet();
      final stats = Stats.fromJson(raw['stats'] as Map<String, dynamic>);
      final at = DateTime.tryParse((raw['exported'] as String?) ?? '');
      return BackupData(progress: progress, units: units, stats: stats, exportedAt: at);
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException('This backup is damaged, so nothing was changed.');
    }
  }
}

/// Remembers when progress was last backed up.
abstract class BackupLog {
  Future<DateTime?> lastBackup();
  Future<void> markBackedUp(DateTime at);
}
