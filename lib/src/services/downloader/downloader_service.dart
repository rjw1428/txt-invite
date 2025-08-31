import 'dart:typed_data';
import 'downloader_stub.dart'
    if (dart.library.html) 'downloader_web.dart'
    if (dart.library.io) 'downloader_mobile.dart';

abstract class FileDownloader {
  static Future<void> downloadFile({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) =>
      FileDownloaderImpl.downloadFile(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );
}