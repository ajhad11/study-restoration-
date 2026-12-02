import 'dart:convert';
import 'package:flutter/foundation.dart';

class DebugLogger {
  /// Log data received from the database
  static void logFetch(String table, dynamic data, {String? queryInfo}) {
    final count = (data is List) ? data.length : (data != null ? 1 : 0);
    final queryString = queryInfo != null ? ' ($queryInfo)' : '';
    debugPrint('======================================================================');
    debugPrint('[DB FETCH] Table: "$table"$queryString | Received: $count row(s)');
    try {
      if (data is List) {
        for (var i = 0; i < data.length; i++) {
          debugPrint('   [$table #$i]: ${jsonEncode(data[i])}');
        }
      } else if (data != null) {
        debugPrint('   [$table]: ${jsonEncode(data)}');
      } else {
        debugPrint('   [$table]: null');
      }
    } catch (_) {
      debugPrint('   [$table]: $data');
    }
    debugPrint('======================================================================');
  }

  /// Log data being sent to the database (INSERT, UPDATE, DELETE)
  static void logSend(String table, String operation, dynamic payload) {
    debugPrint('>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>');
    debugPrint('[DB SEND] Table: "$table" | Action: $operation');
    try {
      debugPrint('   Payload: ${jsonEncode(payload)}');
    } catch (_) {
      debugPrint('   Payload: $payload');
    }
    debugPrint('>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>');
  }

  /// General informative log
  static void logInfo(String message) {
    debugPrint('[BUILDTRACK INFO] $message');
  }

  /// Warning log
  static void logWarning(String message) {
    debugPrint('[BUILDTRACK WARNING] ⚠️ $message');
  }

  /// Error log
  static void logError(String context, dynamic error, [StackTrace? stackTrace]) {
    debugPrint('[BUILDTRACK ERROR] ❌ $context: $error');
    if (stackTrace != null) {
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
