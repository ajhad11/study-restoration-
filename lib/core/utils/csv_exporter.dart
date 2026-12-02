import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'debug_logger.dart';

class CsvExporter {
  static String generateCsvString(List<String> headers, List<List<dynamic>> rows) {
    final List<List<dynamic>> csvData = [headers, ...rows];
    return const ListToCsvConverter().convert(csvData);
  }

  static Future<String?> exportToCsv({
    required String fileNamePrefix,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    try {
      final List<List<dynamic>> csvData = [headers, ...rows];
      final String csvString = const ListToCsvConverter().convert(csvData);

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${fileNamePrefix}_$timestamp.csv';

      Directory? dir;
      if (!kIsWeb) {
        if (Platform.isWindows) {
          dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
        } else {
          dir = await getApplicationDocumentsDirectory();
        }

        final file = File('${dir.path}/$fileName');
        await file.writeAsString(csvString, encoding: utf8);
        DebugLogger.logInfo('CSV successfully exported to: ${file.path}');
        return file.path;
      }
      return null;
    } catch (e, st) {
      DebugLogger.logError('CSV Export failed', e, st);
      return null;
    }
  }
}
