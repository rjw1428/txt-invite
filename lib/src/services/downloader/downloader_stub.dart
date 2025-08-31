import 'dart:typed_data';

class FileDownloaderImpl {
  static Future<void> downloadFile({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async {
    throw UnsupportedError('Platform not supported');
  }
}