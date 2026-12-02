import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/company_transaction_model.dart';
import '../../../../data/models/dashboard_stats_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class CompanyAccountsScreen extends StatefulWidget {
  const CompanyAccountsScreen({super.key});

  @override
  State<CompanyAccountsScreen> createState() => _CompanyAccountsScreenState();
}

class _CompanyAccountsScreenState extends State<CompanyAccountsScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<CompanyTransactionModel> _transactions = [];
  DashboardStatsModel _stats = DashboardStatsModel();
  String _selectedTypeFilter = 'all'; // 'all', 'income', 'expense'

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final txs = await _repo.getCompanyTransactions();
    final stats = await _repo.getDashboardStats();

    if (mounted) {
      setState(() {
        _transactions = txs;
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  List<CompanyTransactionModel> get _filteredTransactions {
    if (_selectedTypeFilter == 'all') return _transactions;
    return _transactions.where((t) => t.transactionType == _selectedTypeFilter).toList();
  }

  void _showAddTransactionDialog() {
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: AppDateFormatter.toIsoDate(DateTime.now()));

    String txType = 'expense';
    String category = 'Office Rent & Maintenance';
    String paymentMethod = 'bank_transfer';

    final categories = [
      'Office Rent & Maintenance',
      'Staff Travel & Fuel',
      'Utility Bills & Internet',
      'Legal, Professional & Audit',
      'Office Supplies & Stationery',
      'Equipment & Asset Purchases',
      'Consultation & Design Overheads',
      'Other Business Income',
      'Other Overhead Expense',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Record Company Account Transaction'),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Expense'),
                            value: 'expense',
                            groupValue: txType,
                            onChanged: (val) => setDialogState(() => txType = val!),
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Income'),
                            value: 'income',
                            groupValue: txType,
                            onChanged: (val) => setDialogState(() => txType = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(labelText: 'Expense / Income Category'),
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setDialogState(() => category = val!),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Transaction Description *',
                        hintText: 'e.g. Head Office Monthly Rent - February',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount (₹) *',
                              prefixText: '₹ ',
                              hintText: '25000',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Date (YYYY-MM-DD)',
                              suffixIcon: Icon(Icons.calendar_today, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: paymentMethod,
                            decoration: const InputDecoration(labelText: 'Payment Method'),
                            items: const [
                              DropdownMenuItem(value: 'bank_transfer', child: Text('Bank Transfer (NEFT/RTGS)')),
                              DropdownMenuItem(value: 'cheque', child: Text('Cheque')),
                              DropdownMenuItem(value: 'upi', child: Text('UPI / Net Banking')),
                              DropdownMenuItem(value: 'cash', child: Text('Cash')),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => paymentMethod = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: refCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Reference Number',
                              hintText: 'e.g. HDFC-RENT-0291',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                  if (amount <= 0 || descCtrl.text.trim().isEmpty) return;

                  final newTx = CompanyTransactionModel(
                    id: const Uuid().v4(),
                    transactionType: txType,
                    transactionDate: dateCtrl.text.trim(),
                    category: category,
                    description: descCtrl.text.trim(),
                    amount: amount,
                    paymentMethod: paymentMethod,
                    referenceNumber: refCtrl.text.trim().isEmpty ? null : refCtrl.text.trim(),
                  );

                  await _repo.addCompanyTransaction(newTx);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                },
                child: const Text('Save Transaction'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading company accounts...');
    }

    final totalIncome = _stats.totalCompanyIncome;
    final totalExpenses = _stats.totalCompanyExpenses;
    final cashBalance = _stats.availableCompanyCashBalance;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Add Transaction Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Company Accounts & Treasury',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage company-level revenue, office overheads, administrative bills, and treasury cash balances.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Record Transaction'),
                onPressed: _showAddTransactionDialog,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Primary Financial Distinction Cards
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Available Cash Balance',
                  value: CurrencyFormatter.format(cashBalance),
                  icon: Icons.account_balance_wallet,
                  iconColor: AppColors.primaryBlue,
                  subtitle: 'Income - Direct Expenses - Supervisor Advances',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Company Gross Revenue',
                  value: CurrencyFormatter.format(totalIncome),
                  icon: Icons.arrow_downward,
                  iconColor: AppColors.growthGreen,
                  subtitle: 'Client payments & business income',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Company Overhead Expenses',
                  value: CurrencyFormatter.format(totalExpenses),
                  icon: Icons.arrow_upward,
                  iconColor: AppColors.dangerRed,
                  subtitle: 'Office rent, utilities, transport',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Clarification Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.security, color: AppColors.primaryBlue, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Accounting Distinction: Available Cash Balance (₹${CurrencyFormatter.formatRounded(cashBalance)}) represents liquid treasury funds. Funds issued to site supervisors (₹${CurrencyFormatter.formatRounded(_stats.fundsIssuedToSupervisors)}) are custodial advances and do NOT count as overhead expenses until spent and accounted.',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.primaryNavy),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Filters Bar
          Row(
            children: [
              const Text('Filter: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(width: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'all', label: Text('All Transactions')),
                  ButtonSegment(value: 'expense', label: Text('Overhead Expenses')),
                  ButtonSegment(value: 'income', label: Text('Income')),
                ],
                selected: {_selectedTypeFilter},
                onSelectionChanged: (set) => setState(() => _selectedTypeFilter = set.first),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Transactions Table
          Card(
            child: _filteredTransactions.isEmpty
                ? const EmptyState(
                    title: 'No Company Transactions Recorded',
                    message: 'Click "Record Transaction" to add office rent, utilities, or other overheads.',
                    icon: Icons.account_balance_outlined,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Description', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Reference No.', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _filteredTransactions.map((tx) {
                        return DataRow(
                          cells: [
                            DataCell(Text(AppDateFormatter.formatDate(tx.transactionDate))),
                            DataCell(Chip(
                              label: Text(tx.transactionType.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                              backgroundColor: tx.isIncome ? AppColors.lightGreen : AppColors.lightRed,
                            )),
                            DataCell(Text(tx.category, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(tx.description)),
                            DataCell(Text(
                              '${tx.isIncome ? '+' : '-'}${CurrencyFormatter.format(tx.amount)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: tx.isIncome ? AppColors.growthGreen : AppColors.mainText,
                              ),
                            )),
                            DataCell(Text(tx.paymentMethod.toUpperCase())),
                            DataCell(Text(tx.referenceNumber ?? '-')),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
