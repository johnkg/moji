import 'file_transfer.dart';

FileTransfer createFileTransfer() => const _NoFiles();

class _NoFiles implements FileTransfer {
  const _NoFiles();

  @override
  bool get supported => false;

  @override
  Future<void> save(String name, String text) async => throw UnsupportedError('No file saving here.');

  @override
  Future<String?> pick() async => null;
}
