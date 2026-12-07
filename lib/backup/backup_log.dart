import 'package:shared_preferences/shared_preferences.dart';

import 'backup.dart';

class SharedPrefsBackupLog implements BackupLog {
  static const String _key = 'last_backup_v1';

  @override
  Future<DateTime?> lastBackup() async {
    final ms = (await SharedPreferences.getInstance()).getInt(_key);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> markBackedUp(DateTime at) async {
    await (await SharedPreferences.getInstance()).setInt(_key, at.millisecondsSinceEpoch);
  }
}
