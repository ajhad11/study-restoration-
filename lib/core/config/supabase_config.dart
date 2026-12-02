import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/debug_logger.dart';

class SupabaseConfig {
  // Read from --dart-define or fallback
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    if (!isConfigured) {
      DebugLogger.logWarning(
        'Supabase URL or Anon Key is missing. Pass --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=... to connect to live cloud database.',
      );
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        publishableKey: anonKey,
        debug: kDebugMode,
      );
      DebugLogger.logInfo('Supabase client initialized successfully with URL: $url');
    } catch (e, st) {
      DebugLogger.logError('Failed to initialize Supabase client', e, st);
      rethrow;
    }
  }
}
