import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseDebugService {
  static const _tables = [
    'profiles',
    'clients',
    'projects',
    'project_supervisors',
    'client_payments',
    'company_transactions',
    'supervisor_fund_transfers',
    'supervisor_expenses',
    'supervisor_fund_returns',
    'supervisor_fund_adjustments',
    'planning_design_costs',
    'expense_categories',
    'attachments',
    'audit_logs',
  ];

  static const _pageSize = 500;

  static Future<void> dumpAllTables() async {
    final client = Supabase.instance.client;

    for (final table in _tables) {
      try {
        final rows = <Map<String, dynamic>>[];
        var offset = 0;

        while (true) {
          final page = await client
              .from(table)
              .select()
              .range(offset, offset + _pageSize - 1);

          rows.addAll(page);
          if (page.length < _pageSize) {
            break;
          }
          offset += _pageSize;
        }

        debugPrint('[Supabase Debug] $table: ${rows.length} rows');
        for (var index = 0; index < rows.length; index++) {
          debugPrint(
            '[Supabase Debug] $table[$index]: ${jsonEncode(rows[index])}',
          );
        }
      } on PostgrestException catch (error, stackTrace) {
        debugPrint(
          '[Supabase Debug] Failed to fetch "$table": '
          '${error.message} (code: ${error.code ?? 'unknown'})',
        );
        debugPrintStack(stackTrace: stackTrace);
      } on Exception catch (error, stackTrace) {
        debugPrint('[Supabase Debug] Failed to fetch "$table": $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }
}
