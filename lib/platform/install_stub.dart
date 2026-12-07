import 'package:flutter/foundation.dart';

import 'install_service.dart';

InstallService createInstallService() => _NoInstall();

class _NoInstall extends ChangeNotifier implements InstallService {
  @override
  bool get installed => false;
  @override
  bool get canPrompt => false;
  @override
  bool get needsManualSteps => false;
  @override
  Future<bool> prompt() async => false;
}
