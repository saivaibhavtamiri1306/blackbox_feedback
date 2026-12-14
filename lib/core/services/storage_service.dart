import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:csv/csv.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/feedback/models/feedback_entry.dart';

class CsvExportResult {
  final String fileName;
  final String savedLocation;
  final String sha256Hash;

  const CsvExportResult({
    required this.fileName,
    required this.savedLocation,
    required this.sha256Hash,
  });
}

class StorageService {
  final _mediaStore = MediaStore();

  /// Copies attached image/video into Downloads/FeedbackApp/Media via MediaStore.
  Future<String?> saveMediaToDownloads(String tempFilePath) async {
    if (Platform.isAndroid) {
      final saveInfo = await _mediaStore.saveFile(
        tempFilePath: tempFilePath,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: 'FeedbackApp/Media',
      );
      return saveInfo?.uri.toString() ?? saveInfo?.name;
    }

    // Safe fallback for iOS / Desktop / tests
    final docsDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(p.join(docsDir.path, 'FeedbackApp', 'Media'));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }

    final targetPath = p.join(
      mediaDir.path,
      '${DateTime.now().millisecondsSinceEpoch}_${p.basename(tempFilePath)}',
    );
    await File(tempFilePath).copy(targetPath);
    return targetPath;
  }

  /// Writes RFC-4180 CSV to Downloads/FeedbackApp and computes exact SHA-256 hash.
  Future<CsvExportResult> exportFeedbacksToCsv(
    List<FeedbackEntry> entries,
  ) async {
    final rows = <List<dynamic>>[
      [
        'Device Owner',
        'User Details',
        'Bug/Issue',
        'User Device',
        'Description and Media Links',
      ],
      ...entries.map((e) => e.toCsvRow()),
    ];

    final csvString = const ListToCsvConverter().convert(rows);
    final csvBytes = utf8.encode(csvString);
    final hash = sha256.convert(csvBytes).toString().substring(0, 16);

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final defaultName = 'feedback_export_$timestamp.csv';

    if (Platform.isAndroid) {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, defaultName));
      await tempFile.writeAsBytes(csvBytes, flush: true);

      final saveInfo = await _mediaStore.saveFile(
        tempFilePath: tempFile.path,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: 'FeedbackApp',
      );

      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      final finalName = saveInfo?.name ?? defaultName;
      return CsvExportResult(
        fileName: finalName,
        savedLocation: 'Downloads/FeedbackApp/$finalName',
        sha256Hash: hash,
      );
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(docsDir.path, 'FeedbackApp'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final outFile = File(p.join(exportDir.path, defaultName));
    await outFile.writeAsBytes(csvBytes, flush: true);

    return CsvExportResult(
      fileName: defaultName,
      savedLocation: outFile.path,
      sha256Hash: hash,
    );
  }
}
