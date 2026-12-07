import 'package:flutter/foundation.dart';

import 'install_stub.dart' if (dart.library.js_interop) 'install_web.dart' as impl;

/// Whether the app can be put on the home screen, and doing it.
abstract class InstallService implements Listenable {
  factory InstallService() => impl.createInstallService();

  /// Already running as an installed app.
  bool get installed;

  /// The browser is offering a one-tap install (Chrome, Edge, Android).
  bool get canPrompt;

  /// iPhone or iPad Safari: no one-tap install, the learner uses Share, then Add to Home Screen.
  bool get needsManualSteps;

  /// Shows the browser's install prompt. Returns true if the learner accepted.
  Future<bool> prompt();
}
