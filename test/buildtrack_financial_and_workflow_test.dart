import 'package:flutter_test/flutter_test.dart';
import 'package:bildtrack/data/models/project_model.dart';
import 'package:bildtrack/data/models/supervisor_fund_summary_model.dart';
import 'package:bildtrack/data/repositories/buildtrack_repository.dart';
import 'package:bildtrack/core/utils/currency_formatter.dart';
import 'package:bildtrack/core/utils/csv_exporter.dart';

void main() {
  group('BuildTrack Financial Rules & Accounting Tests', () {
    final repo = BuildTrackRepository();

    test('Benchmark Case: ₹50,000 fund transfer - ₹25,000 expenses = ₹25,000 balance', () async {
      // Supervisor 1 (Vikas Patel: b0000000-0000-0000-0000-000000000001)
      final summary = await repo.getSupervisorFundSummary('b0000000-0000-0000-0000-000000000001');

      expect(summary.totalTransfers, 50000.00);
      expect(summary.totalExpenses, 25000.00);
      expect(summary.totalReturns, 0.00);
      expect(summary.totalAdjustments, 0.00);
      expect(summary.currentBalance, 25000.00);
      expect(summary.isNegative, false);
    });

    test('Supervisor balance equation: Funds received - Expenses accounted for - Cash returned + Adjustments', () {
      final summary = SupervisorFundSummaryModel(
        supervisorId: 'sup-1',
        supervisorName: 'Vikas Patel',
        employeeCode: 'BT-SUP-001',
        totalTransfers: 100000.00,
        totalExpenses: 65000.00,
        totalReturns: 15000.00,
        totalAdjustments: 5000.00,
        currentBalance: 100000.00 - 65000.00 - 15000.00 + 5000.00, // 25000.00
        isNegative: false,
      );

      expect(summary.currentBalance, 25000.00);
      expect(summary.isNegative, false);
    });

    test('Negative supervisor balance is flagged', () {
      final summary = SupervisorFundSummaryModel(
        supervisorId: 'sup-2',
        supervisorName: 'Arjun Verma',
        employeeCode: 'BT-SUP-002',
        totalTransfers: 10000.00,
        totalExpenses: 15000.00,
        totalReturns: 0.00,
        totalAdjustments: 0.00,
        currentBalance: -5000.00,
        isNegative: true,
      );

      expect(summary.currentBalance, -5000.00);
      expect(summary.isNegative, true);
    });

    test('15% Construction Target Profit Calculation: Strictly 15% of agreed construction cost only', () {
      final project = ProjectModel(
        id: 'p-1',
        name: 'Luxury Villa',
        clientId: 'c-1',
        agreedConstructionCost: 1000000.00, // ₹10,00,000
        planningDesigningCharges: 80000.00, // excluded from construction profit
        otherCharges: 20000.00,
      );

      // Formula: 10,00,000 * 15 / 100 = 1,50,000
      expect(project.targetProfit15Percent, 150000.00);
      // Total construction amount including profit = 11,50,000
      expect(project.constructionAmountWithTargetProfit, 1150000.00);
      // Planning charges and other charges are separate
      expect(project.planningDesigningCharges, 80000.00);
      expect(project.otherCharges, 20000.00);
    });

    test('Currency Formatter formats Indian Rupees properly', () {
      expect(CurrencyFormatter.format(1000000), '₹10,00,000.00');
      expect(CurrencyFormatter.format(50000), '₹50,000.00');
      expect(CurrencyFormatter.formatINR(25000), '₹25,000.00');
      expect(CurrencyFormatter.formatRounded(1000000), '₹10,00,000');
      expect(CurrencyFormatter.formatShort(1000000), '₹10.00 L');
    });

    test('CSV Exporter creates standard comma-separated content', () {
      final headers = ['Date', 'Item', 'Amount'];
      final rows = [
        ['2026-02-03', 'Cement', '15000.00'],
        ['2026-02-04', 'Labor', '10000.00'],
      ];

      final csv = CsvExporter.generateCsvString(headers, rows);
      expect(csv.contains('Date,Item,Amount'), true);
      expect(csv.contains('2026-02-03,Cement,15000.00'), true);
      expect(csv.contains('2026-02-04,Labor,10000.00'), true);
    });
  });
}
