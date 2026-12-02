import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/models/supervisor_fund_summary_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class SupervisorDashboardScreen extends StatefulWidget {
  final VoidCallback onAddExpenseTap;
  final VoidCallback onViewProjectsTap;
  final VoidCallback onViewHistoryTap;
  final VoidCallback onViewFundsTap;

  const SupervisorDashboardScreen({
    super.key,
    required this.onAddExpenseTap,
    required this.onViewProjectsTap,
    required this.onViewHistoryTap,
    required this.onViewFundsTap,
  });

  @override
  State<SupervisorDashboardScreen> createState() => _SupervisorDashboardScreenState();
}

class _SupervisorDashboardScreenState extends State<SupervisorDashboardScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  SupervisorFundSummaryModel? _fundSummary;
  List<ProjectModel> _assignedProjects = [];
  List<SupervisorExpenseModel> _recentExpenses = [];

  @override
  void initState() {
    super.initState();
    _loadSupervisorData();
  }

  Future<void> _loadSupervisorData() async {
    setState(() => _isLoading = true);
    final authState = context.read<AuthCubit>().state;
    final supervisorId = authState is Authenticated
        ? authState.user.id
        : 'b0000000-0000-0000-0000-000000000001';

    final summary = await _repo.getSupervisorFundSummary(supervisorId);
    final projects = await _repo.getProjects(supervisorId: supervisorId);
    final expenses = await _repo.getSupervisorExpenses(supervisorId: supervisorId);

    if (mounted) {
      setState(() {
        _fundSummary = summary;
        _assignedProjects = projects;
        _recentExpenses = expenses.take(5).toList();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final supervisorName = authState is Authenticated ? authState.user.fullName : 'Vikas Patel';
    final empCode = authState is Authenticated ? (authState.user.employeeCode ?? 'BT-SUP-001') : 'BT-SUP-001';

    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Loading site dashboard...'),
      );
    }

    final balance = _fundSummary?.currentBalance ?? 0.0;
    final isNegative = _fundSummary?.isNegative ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Site Supervisor: $supervisorName',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Code: $empCode',
              style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSupervisorData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSupervisorData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Balance Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryNavy, Color(0xFF1E3A8A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'YOUR CURRENT FUND BALANCE',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        InkWell(
                          onTap: widget.onViewFundsTap,
                          child: const Row(
                            children: [
                              Text(
                                'Passbook',
                                style: TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              Icon(Icons.chevron_right, size: 16, color: Colors.white70),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.format(balance),
                      style: TextStyle(
                        color: isNegative ? AppColors.warningOrange : Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24, height: 1),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _fundStat('Total Received', CurrencyFormatter.formatRounded(_fundSummary?.totalTransfers)),
                        _fundStat('Total Spent', CurrencyFormatter.formatRounded(_fundSummary?.totalExpenses)),
                        _fundStat('Cash Returned', CurrencyFormatter.formatRounded(_fundSummary?.totalReturns)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Action Button: Add Expense
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart, size: 20),
                  label: const Text('Record New Site Expense / Material', style: TextStyle(fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: widget.onAddExpenseTap,
                ),
              ),
              const SizedBox(height: 24),

              // Assigned Projects Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Assigned Construction Sites (${_assignedProjects.length})',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.mainText),
                  ),
                  TextButton(
                    onPressed: widget.onViewProjectsTap,
                    child: const Text('View Sites'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_assignedProjects.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text('No projects currently assigned by admin.', style: TextStyle(color: AppColors.secondaryText)),
                    ),
                  ),
                )
              else
                ..._assignedProjects.map((p) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.apartment, color: AppColors.primaryBlue, size: 20),
                        ),
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${p.clientName ?? 'Client'} • ${p.siteAddress ?? 'Site'}'),
                        trailing: StatusBadge(status: p.status),
                      ),
                    )),
              const SizedBox(height: 20),

              // Recent Expenses Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Site Expenses',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.mainText),
                  ),
                  TextButton(
                    onPressed: widget.onViewHistoryTap,
                    child: const Text('Full History'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_recentExpenses.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text('No site expenses recorded yet.', style: TextStyle(color: AppColors.secondaryText)),
                    ),
                  ),
                )
              else
                ..._recentExpenses.map((exp) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.receipt_outlined, color: AppColors.primaryNavy, size: 20),
                        ),
                        title: Text(exp.itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${exp.category} • ${exp.expenseDate}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.format(exp.totalAmount),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            StatusBadge(status: exp.status),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fundStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}
