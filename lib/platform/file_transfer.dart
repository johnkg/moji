import 'file_transfer_stub.dart' if (dart.library.js_interop) 'file_transfer_web.dart' as impl;

/// Saving a text file for the learner and reading one they pick. Only the browser has one.
abstract class FileTransfer {
  /// False where the app cannot save or pick files; the screen then offers copy and paste only.
  bool get supported;

  /// Downloads [text] as a file called [name].
  Future<void> save(String name, String text);

  /// Lets the learner pick a text file and returns its contents, or null if they cancel.
  Future<String?> pick();

  factory FileTransfer() => impl.createFileTransfer();
}
