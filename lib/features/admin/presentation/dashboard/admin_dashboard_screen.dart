import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../data/models/dashboard_stats_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback? onNavigateToProjects;
  final VoidCallback? onNavigateToExpenses;
  final VoidCallback? onNavigateToTransfers;

  const AdminDashboardScreen({
    super.key,
    this.onNavigateToProjects,
    this.onNavigateToExpenses,
    this.onNavigateToTransfers,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  DashboardStatsModel _stats = DashboardStatsModel();
  String _selectedPeriod = 'This Month'; // 'Today', 'This Month', 'This Year', 'All Time'

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    final stats = await _repo.getDashboardStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Calculating live financial ledgers...');
    }

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Controls: Date Filter & Refresh
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Financial & Operations Overview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mainText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Live balances computed from actual transactions. Target profit: 15% on construction cost.',
                      style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Period Selector
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedPeriod,
                          items: const [
                            DropdownMenuItem(value: 'Today', child: Text('Today')),
                            DropdownMenuItem(value: 'This Month', child: Text('This Month')),
                            DropdownMenuItem(value: 'This Year', child: Text('This Year')),
                            DropdownMenuItem(value: 'All Time', child: Text('All Time')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedPeriod = val);
                              _loadDashboardData();
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Refresh Data'),
                      onPressed: _loadDashboardData,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Top Primary Metric Cards (Grid)
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth > 1100 ? 4 : (constraints.maxWidth > 700 ? 2 : 1);
                return GridView.count(
                  crossAxisCount: count,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.8,
                  children: [
                    StatCard(
                      title: 'Available Cash Balance',
                      value: CurrencyFormatter.format(_stats.availableCompanyCashBalance),
                      icon: Icons.account_balance_wallet,
                      iconColor: AppColors.primaryBlue,
                      subtitle: 'Treasury liquid funds',
                    ),
                    StatCard(
                      title: 'Client Payments Received',
                      value: CurrencyFormatter.format(_stats.totalClientPaymentsReceived),
                      icon: Icons.payments,
                      iconColor: AppColors.growthGreen,
                      subtitle: 'Collected across all projects',
                    ),
                    StatCard(
                      title: 'Total Construction Cost',
                      value: CurrencyFormatter.format(_stats.totalConstructionCost),
                      icon: Icons.apartment,
                      iconColor: AppColors.primaryNavy,
                      subtitle: '${_stats.activeProjects} active project sites',
                    ),
                    StatCard(
                      title: 'Target Construction Profit',
                      value: CurrencyFormatter.format(_stats.estimatedConstructionProfit),
                      icon: Icons.trending_up,
                      iconColor: AppColors.growthGreen,
                      subtitle: '15% fixed target margin',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Secondary KPI Cards (Supervisors & Planning)
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth > 1100 ? 4 : (constraints.maxWidth > 700 ? 2 : 1);
                return GridView.count(
                  crossAxisCount: count,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.8,
                  children: [
                    StatCard(
                      title: 'Funds Issued to Supervisors',
                      value: CurrencyFormatter.format(_stats.fundsIssuedToSupervisors),
                      icon: Icons.send_time_extension,
                      iconColor: AppColors.warningOrange,
                      subtitle: 'Total advances transferred',
                      onTap: widget.onNavigateToTransfers,
                    ),
                    StatCard(
                      title: 'Outstanding Supervisor Funds',
                      value: CurrencyFormatter.format(_stats.outstandingSupervisorFundBalances),
                      icon: Icons.pending_actions,
                      iconColor: AppColors.warningOrange,
                      subtitle: 'Held by site supervisors',
                      onTap: widget.onNavigateToTransfers,
                    ),
                    StatCard(
                      title: 'Planning & Designing Costs',
                      value: CurrencyFormatter.format(_stats.totalPlanningAndDesigningCosts),
                      icon: Icons.architecture,
                      iconColor: const Color(0xFF8B5CF6),
                      subtitle: 'Architectural & design fees',
                    ),
                    StatCard(
                      title: 'Company Overhead Expenses',
                      value: CurrencyFormatter.format(_stats.totalCompanyExpenses),
                      icon: Icons.receipt_long,
                      iconColor: AppColors.dangerRed,
                      subtitle: 'Office, rent, travel & ops',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),

            // Project Expense Summary Table
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Project-Wise Construction Cost & Profit Summary',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mainText,
                          ),
                        ),
                        if (widget.onNavigateToProjects != null)
                          TextButton.icon(
                            icon: const Text('View All Projects'),
                            label: const Icon(Icons.arrow_forward, size: 14),
                            onPressed: widget.onNavigateToProjects,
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
                          DataColumn(label: Text('Agreed Cost', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Spent to Date', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Budget Balance', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Target 15% Profit', style: TextStyle(fontWeight: FontWeight.w600))),
                        ],
                        rows: _stats.projectExpenseSummaries.map((item) {
                          return DataRow(
                            cells: [
                              DataCell(Text(item.projectName, style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(Text(item.clientName)),
                              DataCell(Text(CurrencyFormatter.format(item.agreedCost))),
                              DataCell(Text(CurrencyFormatter.format(item.totalSpent))),
                              DataCell(Text(
                                CurrencyFormatter.format(item.budgetBalance),
                                style: TextStyle(
                                  color: item.budgetBalance < 0 ? AppColors.dangerRed : AppColors.mainText,
                                  fontWeight: FontWeight.w600,
                                ),
                              )),
                              DataCell(Text(
                                CurrencyFormatter.format(item.targetProfit),
                                style: const TextStyle(color: AppColors.growthGreen, fontWeight: FontWeight.w600),
                              )),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Bottom Two Columns: Recent Transactions & Recent Purchases
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recent Company Transactions
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Recent Company Overhead Transactions',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 16),
                          if (_stats.recentTransactions.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No transactions recorded yet', style: TextStyle(color: AppColors.secondaryText)),
                            )
                          else
                            ..._stats.recentTransactions.map((tx) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: tx.isIncome ? AppColors.lightGreen : AppColors.lightRed,
                                      child: Icon(
                                        tx.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                                        size: 16,
                                        color: tx.isIncome ? AppColors.growthGreen : AppColors.dangerRed,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tx.description,
                                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            '${tx.category} • ${AppDateFormatter.formatDate(tx.transactionDate)}',
                                            style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${tx.isIncome ? '+' : '-'}${CurrencyFormatter.format(tx.amount)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: tx.isIncome ? AppColors.growthGreen : AppColors.mainText,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                // Recent Site Purchases
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Site Purchases & Expenses',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              if (widget.onNavigateToExpenses != null)
                                TextButton(
                                  onPressed: widget.onNavigateToExpenses,
                                  child: const Text('View All', style: TextStyle(fontSize: 12)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_stats.recentPurchases.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No site purchases recorded yet', style: TextStyle(color: AppColors.secondaryText)),
                            )
                          else
                            ..._stats.recentPurchases.map((exp) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.shopping_bag_outlined, size: 16, color: AppColors.primaryBlue),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            exp.itemName,
                                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            '${exp.projectName ?? 'Site'} • By ${exp.supervisorName ?? 'Supervisor'}',
                                            style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          CurrencyFormatter.format(exp.totalAmount),
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        StatusBadge(status: exp.status),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
