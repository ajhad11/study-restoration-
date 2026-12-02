import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/profile_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class AdminExpensesScreen extends StatefulWidget {
  const AdminExpensesScreen({super.key});

  @override
  State<AdminExpensesScreen> createState() => _AdminExpensesScreenState();
}

class _AdminExpensesScreenState extends State<AdminExpensesScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<SupervisorExpenseModel> _expenses = [];
  List<ProjectModel> _projects = [];
  List<ProfileModel> _supervisors = [];

  String _searchQuery = '';
  String _selectedSupervisorFilter = 'all';
  String _selectedProjectFilter = 'all';
  String _selectedCategoryFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final expenses = await _repo.getSupervisorExpenses();
    final projects = await _repo.getProjects();
    final supervisors = await _repo.getSupervisors();

    if (mounted) {
      setState(() {
        _expenses = expenses;
        _projects = projects;
        _supervisors = supervisors;
        _isLoading = false;
      });
    }
  }

  List<SupervisorExpenseModel> get _filteredExpenses {
    return _expenses.where((e) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          e.itemName.toLowerCase().contains(q) ||
          (e.supplierName != null && e.supplierName!.toLowerCase().contains(q)) ||
          (e.projectName != null && e.projectName!.toLowerCase().contains(q)) ||
          (e.supervisorName != null && e.supervisorName!.toLowerCase().contains(q));

      final matchesSup = _selectedSupervisorFilter == 'all' || e.supervisorId == _selectedSupervisorFilter;
      final matchesPrj = _selectedProjectFilter == 'all' || e.projectId == _selectedProjectFilter;
      final matchesCat = _selectedCategoryFilter == 'all' || e.category == _selectedCategoryFilter;

      return matchesSearch && matchesSup && matchesPrj && matchesCat;
    }).toList();
  }

  void _showExpenseDetailDialog(SupervisorExpenseModel expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.receipt_long, color: AppColors.primaryNavy),
            const SizedBox(width: 8),
            Text('Expense Details: ${expense.itemName}'),
          ],
        ),
        content: SizedBox(
          width: 550,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      CurrencyFormatter.format(expense.totalAmount),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText),
                    ),
                    StatusBadge(status: expense.status),
                  ],
                ),
                const SizedBox(height: 16),
                _detailRow('Item / Description:', expense.itemName),
                _detailRow('Category:', expense.category),
                _detailRow('Date of Purchase:', AppDateFormatter.formatDate(expense.expenseDate)),
                _detailRow('Project Site:', expense.projectName ?? 'Site'),
                _detailRow('Client:', expense.clientName ?? 'Client'),
                _detailRow('Logged by Supervisor:', expense.supervisorName ?? 'Supervisor'),
                _detailRow('Quantity & Rate:', '${expense.quantity} ${expense.unit ?? 'units'} @ ₹${expense.unitPrice.toStringAsFixed(2)}/unit'),
                _detailRow('Supplier / Vendor:', expense.supplierName ?? 'Not specified'),
                _detailRow('Notes:', expense.notes ?? 'No notes entered'),
                const Divider(height: 24),

                // Receipt Photo Section
                const Text('Receipt / Bill Attachment:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                if (expense.receiptUrl != null && expense.receiptUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      expense.receiptUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 100,
                        color: AppColors.background,
                        alignment: Alignment.center,
                        child: const Text('Receipt image attachment recorded'),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.receipt_outlined, color: AppColors.secondaryText, size: 20),
                        SizedBox(width: 8),
                        Text('No receipt image uploaded for this expense.', style: TextStyle(color: AppColors.secondaryText)),
                      ],
                    ),
                  ),

                if (expense.isFlagged && expense.flagReason != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.lightRed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Flag Reason: ${expense.flagReason}',
                      style: const TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          if (!expense.isFlagged)
            OutlinedButton.icon(
              icon: const Icon(Icons.flag_outlined, size: 16, color: AppColors.dangerRed),
              label: const Text('Flag Entry', style: TextStyle(color: AppColors.dangerRed)),
              onPressed: () {
                Navigator.pop(ctx);
                _showFlagDialog(expense);
              },
            ),
          if (expense.isFlagged)
            ElevatedButton(
              onPressed: () async {
                await _repo.updateExpenseStatus(expense.id, 'verified');
                if (ctx.mounted) Navigator.pop(ctx);
                _loadData();
              },
              child: const Text('Clear Flag / Verify'),
            ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFlagDialog(SupervisorExpenseModel expense) {
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Flag Suspicious / Incorrect Expense'),
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Flagging an expense will exclude it from project financial balance calculations until reviewed and corrected.'),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Audit Flag Reason *', hintText: 'e.g. Rate higher than market or missing voucher'),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              await _repo.updateExpenseStatus(expense.id, 'flagged', flagReason: reasonCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              _loadData();
            },
            child: const Text('Confirm Flag'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.secondaryText, fontSize: 13)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.mainText, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading purchases & expenses ledger...');
    }

    final totalSpent = _expenses.fold<double>(0.0, (sum, e) => sum + e.totalAmount);
    final categories = _repo.getConstructionCategories();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Expenses and Purchases Review',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Central audit log of all supervisor purchases, labor payments, material quantities, and receipts.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Total Purchases Accounted: ${CurrencyFormatter.format(totalSpent)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filters Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 250,
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search material, supplier...',
                        prefixIcon: Icon(Icons.search, size: 20),
                        isDense: true,
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                  ),
                  DropdownButton<String>(
                    value: _selectedSupervisorFilter,
                    hint: const Text('All Supervisors'),
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('All Supervisors')),
                      ..._supervisors.map((s) => DropdownMenuItem(value: s.id, child: Text(s.fullName))),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedSupervisorFilter = val);
                    },
                  ),
                  DropdownButton<String>(
                    value: _selectedProjectFilter,
                    hint: const Text('All Projects'),
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('All Projects')),
                      ..._projects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedProjectFilter = val);
                    },
                  ),
                  DropdownButton<String>(
                    value: _selectedCategoryFilter,
                    hint: const Text('All Categories'),
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('All Categories')),
                      ...categories.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategoryFilter = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Purchases Master Table
          Card(
            child: _filteredExpenses.isEmpty
                ? const EmptyState(
                    title: 'No Purchases Found',
                    message: 'Supervisor site purchases will appear here in real-time as logged from the mobile app.',
                    icon: Icons.shopping_cart_outlined,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Item / Description', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Project Site', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Supervisor', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Quantity & Rate', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Total Amount', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Receipt', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _filteredExpenses.map((exp) {
                        return DataRow(
                          cells: [
                            DataCell(Text(AppDateFormatter.formatDate(exp.expenseDate))),
                            DataCell(
                              InkWell(
                                onTap: () => _showExpenseDetailDialog(exp),
                                child: Text(
                                  exp.itemName,
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                                ),
                              ),
                            ),
                            DataCell(Text(exp.category)),
                            DataCell(Text(exp.projectName ?? 'Site')),
                            DataCell(Text(exp.supervisorName ?? 'Supervisor')),
                            DataCell(Text('${exp.quantity} ${exp.unit ?? ''} @ ₹${exp.unitPrice.toStringAsFixed(0)}')),
                            DataCell(Text(
                              CurrencyFormatter.format(exp.totalAmount),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )),
                            DataCell(StatusBadge(status: exp.status)),
                            DataCell(
                              exp.receiptUrl != null && exp.receiptUrl!.isNotEmpty
                                  ? const Icon(Icons.receipt, color: AppColors.primaryBlue, size: 18)
                                  : const Text('-', style: TextStyle(color: AppColors.secondaryText)),
                            ),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primaryBlue),
                                tooltip: 'Review Details & Receipt',
                                onPressed: () => _showExpenseDetailDialog(exp),
                              ),
                            ),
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
