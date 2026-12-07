import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'install_service.dart';

InstallService createInstallService() => _BrowserInstall();

/// index.html catches the browser's `beforeinstallprompt` early (it can fire before Dart starts) and
/// keeps it on `window.mojiInstallEvent`, then fires `moji-install` on the window. This reads that.
class _BrowserInstall extends ChangeNotifier implements InstallService {
  _BrowserInstall() {
    web.window.addEventListener('moji-install', (web.Event _) {
      notifyListeners();
    }.toJS);
    web.window.addEventListener('appinstalled', (web.Event _) {
      _justInstalled = true;
      notifyListeners();
    }.toJS);
  }

  bool _justInstalled = false;

  JSObject? get _event {
    // A missing property comes back as null.
    return web.window.getProperty<JSAny?>('mojiInstallEvent'.toJS) as JSObject?;
  }

  @override
  bool get installed {
    if (_justInstalled) return true;
    if (web.window.matchMedia('(display-mode: standalone)').matches) return true;
    // iOS Safari sets navigator.standalone when launched from the home screen.
    final standalone = (web.window.navigator as JSObject).getProperty<JSAny?>('standalone'.toJS);
    return (standalone as JSBoolean?)?.toDart ?? false;
  }

  @override
  bool get canPrompt => !installed && _event != null;

  @override
  bool get needsManualSteps {
    if (installed) return false;
    final agent = web.window.navigator.userAgent;
    final touchMac = agent.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1;
    return agent.contains('iPhone') || agent.contains('iPad') || touchMac;
  }

  @override
  Future<bool> prompt() async {
    final event = _event;
    if (event == null) return false;
    event.callMethod<JSAny?>('prompt'.toJS);
    final choice = await event.getProperty<JSPromise<JSObject>>('userChoice'.toJS).toDart;
    final accepted = choice.getProperty<JSString>('outcome'.toJS).toDart == 'accepted';
    // A prompt event can be used once.
    web.window.setProperty('mojiInstallEvent'.toJS, null);
    notifyListeners();
    return accepted;
  }
}
