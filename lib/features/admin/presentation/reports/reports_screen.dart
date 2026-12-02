import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/csv_exporter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/client_payment_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/models/company_transaction_model.dart';
import '../../../../data/models/supervisor_fund_summary_model.dart';
import '../../../../data/models/planning_design_cost_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  String _selectedReportType = 'project_profit'; // 'project_profit', 'client_payments', 'site_purchases', 'supervisor_balances', 'company_accounts', 'planning_costs'

  List<ProjectModel> _projects = [];
  List<ClientPaymentModel> _payments = [];
  List<SupervisorExpenseModel> _expenses = [];
  List<CompanyTransactionModel> _transactions = [];
  List<SupervisorFundSummaryModel> _fundSummaries = [];
  List<PlanningDesignCostModel> _planningCosts = [];

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    setState(() => _isLoading = true);
    final projects = await _repo.getProjects();
    final payments = await _repo.getClientPayments();
    final expenses = await _repo.getSupervisorExpenses();
    final transactions = await _repo.getCompanyTransactions();
    final fundSummaries = await _repo.getSupervisorFundSummaries();
    final planningCosts = await _repo.getPlanningDesignCosts();

    if (mounted) {
      setState(() {
        _projects = projects;
        _payments = payments;
        _expenses = expenses;
        _transactions = transactions;
        _fundSummaries = fundSummaries;
        _planningCosts = planningCosts;
        _isLoading = false;
      });
    }
  }

  Future<void> _exportCurrentReportToCsv() async {
    List<String> headers = [];
    List<List<dynamic>> rows = [];
    String prefix = 'buildtrack_report';

    switch (_selectedReportType) {
      case 'project_profit':
        prefix = 'project_construction_profit';
        headers = [
          'Project Name',
          'Client',
          'Status',
          'Agreed Construction Cost (INR)',
          'Actual Site Expenses (INR)',
          'Construction Budget Balance (INR)',
          'Target 15% Profit (INR)',
          'Agreed + 15% Profit (INR)',
        ];
        rows = _projects.map((p) {
          final pExp = _expenses
              .where((e) => e.projectId == p.id && e.status != 'flagged')
              .fold<double>(0.0, (s, e) => s + e.totalAmount);
          return [
            p.name,
            p.clientName ?? 'Client',
            p.status,
            p.agreedConstructionCost,
            pExp,
            p.agreedConstructionCost - pExp,
            p.targetProfit15Percent,
            p.constructionAmountWithTargetProfit,
          ];
        }).toList();
        break;

      case 'client_payments':
        prefix = 'client_payments_statement';
        headers = ['Date', 'Client', 'Project', 'Amount (INR)', 'Payment Mode', 'Reference No', 'Notes'];
        rows = _payments.map((p) => [
          p.paymentDate,
          p.clientName ?? 'Client',
          p.projectName ?? 'General',
          p.amount,
          p.paymentMethod,
          p.referenceNumber ?? '',
          p.notes ?? '',
        ]).toList();
        break;

      case 'site_purchases':
        prefix = 'site_purchases_report';
        headers = ['Date', 'Item Name', 'Category', 'Project', 'Supervisor', 'Quantity', 'Rate', 'Total Amount (INR)', 'Status'];
        rows = _expenses.map((e) => [
          e.expenseDate,
          e.itemName,
          e.category,
          e.projectName ?? '',
          e.supervisorName ?? '',
          e.quantity,
          e.unitPrice,
          e.totalAmount,
          e.status,
        ]).toList();
        break;

      case 'supervisor_balances':
        prefix = 'supervisor_fund_ledger';
        headers = ['Supervisor Name', 'Employee Code', 'Total Advances Received', 'Total Expenses Logged', 'Cash Returned', 'Outstanding Balance'];
        rows = _fundSummaries.map((s) => [
          s.supervisorName,
          s.employeeCode ?? '',
          s.totalTransfers,
          s.totalExpenses,
          s.totalReturns,
          s.currentBalance,
        ]).toList();
        break;

      case 'company_accounts':
        prefix = 'company_income_expenses';
        headers = ['Date', 'Type', 'Category', 'Description', 'Amount (INR)', 'Payment Method', 'Reference'];
        rows = _transactions.map((t) => [
          t.transactionDate,
          t.transactionType,
          t.category,
          t.description,
          t.amount,
          t.paymentMethod,
          t.referenceNumber ?? '',
        ]).toList();
        break;

      case 'planning_costs':
        prefix = 'planning_and_design_costs';
        headers = ['Date', 'Project', 'Client', 'Service Category', 'Amount (INR)', 'Status', 'Notes'];
        rows = _planningCosts.map((c) => [
          c.costDate,
          c.projectName ?? '',
          c.clientName ?? '',
          c.categoryDisplayName,
          c.amount,
          c.paymentStatus,
          c.notes ?? '',
        ]).toList();
        break;
    }

    final path = await CsvExporter.exportToCsv(
      fileNamePrefix: prefix,
      headers: headers,
      rows: rows,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(path != null ? 'Report successfully exported to: $path' : 'Report exported successfully.'),
          backgroundColor: AppColors.growthGreen,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Generating financial reports...');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Export Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Financial & Operational Reports',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Audit statements, 15% construction profit analysis, supervisor passbooks, and CSV export.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Export to CSV'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.growthGreen),
                onPressed: _exportCurrentReportToCsv,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Report Type Selector Tabs
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _tabButton('Project 15% Profit Report', 'project_profit', Icons.trending_up),
                    const SizedBox(width: 8),
                    _tabButton('Client Payments Statement', 'client_payments', Icons.payments),
                    const SizedBox(width: 8),
                    _tabButton('Site Purchases & Materials', 'site_purchases', Icons.shopping_bag),
                    const SizedBox(width: 8),
                    _tabButton('Supervisor Fund Ledgers', 'supervisor_balances', Icons.account_balance_wallet),
                    const SizedBox(width: 8),
                    _tabButton('Company Treasury & Overheads', 'company_accounts', Icons.business),
                    const SizedBox(width: 8),
                    _tabButton('Planning & Designing Register', 'planning_costs', Icons.architecture),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Render Selected Report Table
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _buildSelectedReportView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String title, String value, IconData icon) {
    final isSelected = _selectedReportType == value;
    return InkWell(
      onTap: () => setState(() => _selectedReportType = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.secondaryText),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.mainText,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedReportView() {
    switch (_selectedReportType) {
      case 'project_profit':
        final totalAgreed = _projects.fold<double>(0.0, (s, p) => s + p.agreedConstructionCost);
        final totalTargetProfit = _projects.fold<double>(0.0, (s, p) => s + p.targetProfit15Percent);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Construction Cost & 15% Target Profit Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  'Total Target Profit: ${CurrencyFormatter.format(totalTargetProfit)} (on ${CurrencyFormatter.format(totalAgreed)} Cost)',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.growthGreen),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                columns: const [
                  DataColumn(label: Text('Project Name', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Agreed Construction Cost', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Actual Site Expenses', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Budget Balance', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Target 15% Profit', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Cost + 15% Profit', style: TextStyle(fontWeight: FontWeight.w600))),
                ],
                rows: _projects.map((p) {
                  final pExp = _expenses
                      .where((e) => e.projectId == p.id && e.status != 'flagged')
                      .fold<double>(0.0, (s, e) => s + e.totalAmount);
                  final balance = p.agreedConstructionCost - pExp;

                  return DataRow(
                    cells: [
                      DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                      DataCell(Text(p.clientName ?? 'Client')),
                      DataCell(Text(CurrencyFormatter.format(p.agreedConstructionCost))),
                      DataCell(Text(CurrencyFormatter.format(pExp))),
                      DataCell(Text(
                        CurrencyFormatter.format(balance),
                        style: TextStyle(color: balance < 0 ? AppColors.dangerRed : AppColors.mainText, fontWeight: FontWeight.w600),
                      )),
                      DataCell(Text(
                        CurrencyFormatter.format(p.targetProfit15Percent),
                        style: const TextStyle(color: AppColors.growthGreen, fontWeight: FontWeight.bold),
                      )),
                      DataCell(Text(CurrencyFormatter.format(p.constructionAmountWithTargetProfit))),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );

      case 'client_payments':
        final totalReceived = _payments.fold<double>(0.0, (s, p) => s + p.amount);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Client Inward Receipts Statement', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Total Received: ${CurrencyFormatter.format(totalReceived)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.growthGreen)),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                columns: const [
                  DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Project', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Amount (INR)', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Reference No.', style: TextStyle(fontWeight: FontWeight.w600))),
                ],
                rows: _payments.map((p) => DataRow(
                  cells: [
                    DataCell(Text(AppDateFormatter.formatDate(p.paymentDate))),
                    DataCell(Text(p.clientName ?? 'Client', style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(p.projectName ?? 'General Advance')),
                    DataCell(Text(CurrencyFormatter.format(p.amount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.growthGreen))),
                    DataCell(Text(p.paymentMethod.toUpperCase())),
                    DataCell(Text(p.referenceNumber ?? '-')),
                  ],
                )).toList(),
              ),
            ),
          ],
        );

      case 'supervisor_balances':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Supervisor Outstanding Balances Passbook', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                columns: const [
                  DataColumn(label: Text('Supervisor', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Employee Code', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Advances Received (+)', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Expenses Accounted (-)', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Cash Returned (-)', style: TextStyle(fontWeight: FontWeight.w600))),
                  DataColumn(label: Text('Current Balance', style: TextStyle(fontWeight: FontWeight.w600))),
                ],
                rows: _fundSummaries.map((s) => DataRow(
                  cells: [
                    DataCell(Text(s.supervisorName, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(s.employeeCode ?? '-')),
                    DataCell(Text(CurrencyFormatter.format(s.totalTransfers))),
                    DataCell(Text(CurrencyFormatter.format(s.totalExpenses))),
                    DataCell(Text(CurrencyFormatter.format(s.totalReturns))),
                    DataCell(Text(
                      CurrencyFormatter.format(s.currentBalance),
                      style: TextStyle(fontWeight: FontWeight.bold, color: s.isNegative ? AppColors.dangerRed : AppColors.mainText),
                    )),
                  ],
                )).toList(),
              ),
            ),
          ],
        );

      default:
        return const Center(child: Text('Report details loaded and ready for CSV export.'));
    }
  }
}
