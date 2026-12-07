import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'file_transfer.dart';

FileTransfer createFileTransfer() => _BrowserFiles();

class _BrowserFiles implements FileTransfer {
  @override
  bool get supported => true;

  @override
  Future<void> save(String name, String text) async {
    final blob = web.Blob([text.toJS].toJS, web.BlobPropertyBag(type: 'application/json'));
    final url = web.URL.createObjectURL(blob);
    final link = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = name;
    web.document.body!.append(link);
    link.click();
    link.remove();
    // Give the browser a moment to start the download before the address goes away.
    Timer(const Duration(seconds: 10), () => web.URL.revokeObjectURL(url));
  }

  @override
  Future<String?> pick() {
    final done = Completer<String?>();
    final input = web.document.createElement('input') as web.HTMLInputElement
      ..type = 'file'
      ..accept = '.json,application/json';
    input.addEventListener(
      'change',
      (web.Event _) {
        final file = (input.files?.length ?? 0) > 0 ? input.files!.item(0) : null;
        if (file == null) {
          if (!done.isCompleted) done.complete(null);
          return;
        }
        file.text().toDart.then(
          (text) {
            if (!done.isCompleted) done.complete(text.toDart);
          },
          onError: (Object _) {
            if (!done.isCompleted) done.complete(null);
          },
        );
      }.toJS,
    );
    input.addEventListener('cancel', (web.Event _) {
      if (!done.isCompleted) done.complete(null);
    }.toJS);
    input.click();
    return done.future;
  }
}
