import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<SupervisorExpenseModel> _expenses = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    final authState = context.read<AuthCubit>().state;
    String? supervisorId;
    if (authState is Authenticated) {
      supervisorId = authState.user.id;
    }

    final expenses = await _repo.getSupervisorExpenses(supervisorId: supervisorId);
    if (mounted) {
      setState(() {
        _expenses = expenses;
        _isLoading = false;
      });
    }
  }

  List<SupervisorExpenseModel> get _filteredExpenses {
    if (_searchQuery.isEmpty) return _expenses;
    final q = _searchQuery.toLowerCase();
    return _expenses.where((e) {
      return e.itemName.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q) ||
          (e.projectName != null && e.projectName!.toLowerCase().contains(q)) ||
          (e.supplierName != null && e.supplierName!.toLowerCase().contains(q));
    }).toList();
  }

  void _showExpenseDetail(SupervisorExpenseModel exp) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    exp.itemName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                StatusBadge(status: exp.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.format(exp.totalAmount),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
            ),
            const SizedBox(height: 16),
            _infoTile('Site Project', exp.projectName ?? 'Site'),
            _infoTile('Category', exp.category),
            _infoTile('Purchase Date', AppDateFormatter.formatDate(exp.expenseDate)),
            _infoTile('Quantity & Rate', '${exp.quantity} ${exp.unit ?? ''} @ ₹${exp.unitPrice.toStringAsFixed(2)}'),
            _infoTile('Supplier', exp.supplierName ?? 'Not specified'),
            if (exp.notes != null) _infoTile('Notes', exp.notes!),
            const SizedBox(height: 16),
            if (exp.receiptUrl != null && exp.receiptUrl!.isNotEmpty) ...[
              const Text('Receipt Attachment:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  exp.receiptUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 80,
                    color: AppColors.background,
                    alignment: Alignment.center,
                    child: const Text('Receipt attachment stored on file'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Loading purchases history...'),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Expense History'),
      ),
      body: Column(
        children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search material, vendor, site...',
                prefixIcon: Icon(Icons.search, size: 20),
                isDense: true,
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),

          // Expenses List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadExpenses,
              child: _filteredExpenses.isEmpty
                  ? const EmptyState(
                      title: 'No Purchases Found',
                      message: 'Your recorded site expenses will appear here.',
                      icon: Icons.history_outlined,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final exp = _filteredExpenses[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            onTap: () => _showExpenseDetail(exp),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primaryBlue),
                            ),
                            title: Text(exp.itemName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${exp.projectName ?? 'Site'} • ${AppDateFormatter.formatDate(exp.expenseDate)}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.format(exp.totalAmount),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                StatusBadge(status: exp.status),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
