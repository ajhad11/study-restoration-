import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/config/supabase_config.dart';
import '../../core/utils/debug_logger.dart';

class StorageRepository {
  static final StorageRepository _instance = StorageRepository._internal();
  factory StorageRepository() => _instance;
  StorageRepository._internal();

  SupabaseClient? get _client => SupabaseConfig.isConfigured ? Supabase.instance.client : null;

  Future<String?> uploadReceiptImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final uniqueName = '${const Uuid().v4()}_$fileName';
    DebugLogger.logSend('storage.receipts', 'UPLOAD', {'file': uniqueName, 'size_bytes': bytes.length});

    if (_client != null) {
      try {
        await _client!.storage.from('receipts').uploadBinary(
          uniqueName,
          bytes,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );
        final publicUrl = _client!.storage.from('receipts').getPublicUrl(uniqueName);
        DebugLogger.logInfo('Uploaded receipt image to Supabase: $publicUrl');
        return publicUrl;
      } catch (e, st) {
        DebugLogger.logError('Failed to upload receipt to Supabase Storage', e, st);
      }
    }

    // Fallback: return a data placeholder URL for testing
    return 'uploaded_receipts/$uniqueName';
  }
}
