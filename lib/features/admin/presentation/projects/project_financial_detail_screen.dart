import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/client_payment_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/models/planning_design_cost_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class ProjectFinancialDetailScreen extends StatefulWidget {
  final ProjectModel project;
  final VoidCallback onBack;

  const ProjectFinancialDetailScreen({
    super.key,
    required this.project,
    required this.onBack,
  });

  @override
  State<ProjectFinancialDetailScreen> createState() => _ProjectFinancialDetailScreenState();
}

class _ProjectFinancialDetailScreenState extends State<ProjectFinancialDetailScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ClientPaymentModel> _payments = [];
  List<SupervisorExpenseModel> _expenses = [];
  List<PlanningDesignCostModel> _planningCosts = [];

  @override
  void initState() {
    super.initState();
    _loadProjectFinancials();
  }

  Future<void> _loadProjectFinancials() async {
    setState(() => _isLoading = true);
    final payments = await _repo.getClientPayments(projectId: widget.project.id);
    final expenses = await _repo.getSupervisorExpenses(projectId: widget.project.id);
    final planningCosts = await _repo.getPlanningDesignCosts(projectId: widget.project.id);

    if (mounted) {
      setState(() {
        _payments = payments;
        _expenses = expenses;
        _planningCosts = planningCosts;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading project financial statement...');
    }

    final totalPaymentsReceived = _payments.fold<double>(0.0, (sum, p) => sum + p.amount);
    final totalConstructionExpenses = _expenses
        .where((e) => e.status != 'flagged')
        .fold<double>(0.0, (sum, e) => sum + e.totalAmount);
    final totalPlanningExpenses = _planningCosts.fold<double>(0.0, (sum, p) => sum + p.amount);

    final agreedConstructionCost = widget.project.agreedConstructionCost;
    final constructionBudgetBalance = agreedConstructionCost - totalConstructionExpenses;

    // 15% target profit on construction cost ONLY
    final targetProfit15Percent = agreedConstructionCost * 0.15;
    final constructionAmountWithTargetProfit = agreedConstructionCost * 1.15;
    final realizedCashMargin = totalPaymentsReceived - totalConstructionExpenses;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back Button & Title Header
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBack,
                tooltip: 'Back to Projects',
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.project.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                      ),
                      const SizedBox(width: 12),
                      StatusBadge(status: widget.project.status),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Client: ${widget.project.clientName ?? 'Dr. Rajan Nair'} • Site: ${widget.project.siteAddress ?? 'Site Address'}',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Primary Financial KPI Cards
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
                    title: 'Agreed Construction Cost',
                    value: CurrencyFormatter.format(agreedConstructionCost),
                    icon: Icons.gavel,
                    iconColor: AppColors.primaryNavy,
                    subtitle: 'Base contract value',
                  ),
                  StatCard(
                    title: 'Target Construction Profit',
                    value: CurrencyFormatter.format(targetProfit15Percent),
                    icon: Icons.trending_up,
                    iconColor: AppColors.growthGreen,
                    subtitle: '15% of construction cost only',
                  ),
                  StatCard(
                    title: 'Construction Cost + Profit',
                    value: CurrencyFormatter.format(constructionAmountWithTargetProfit),
                    icon: Icons.account_balance,
                    iconColor: AppColors.primaryBlue,
                    subtitle: 'Agreed cost + 15% margin',
                  ),
                  StatCard(
                    title: 'Construction Cost Balance',
                    value: CurrencyFormatter.format(constructionBudgetBalance),
                    icon: Icons.pie_chart,
                    iconColor: constructionBudgetBalance < 0 ? AppColors.dangerRed : AppColors.primaryBlue,
                    subtitle: 'Remaining budget to spend',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Secondary Financial Cards: Payments vs Expenses vs Realized Margin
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
                    title: 'Client Payments Received',
                    value: CurrencyFormatter.format(totalPaymentsReceived),
                    icon: Icons.payments,
                    iconColor: AppColors.growthGreen,
                    subtitle: '${_payments.length} installments recorded',
                  ),
                  StatCard(
                    title: 'Actual Site Expenses',
                    value: CurrencyFormatter.format(totalConstructionExpenses),
                    icon: Icons.shopping_cart,
                    iconColor: AppColors.dangerRed,
                    subtitle: '${_expenses.length} purchases accounted',
                  ),
                  StatCard(
                    title: 'Realized Cash Margin',
                    value: CurrencyFormatter.format(realizedCashMargin),
                    icon: Icons.account_balance_wallet,
                    iconColor: realizedCashMargin >= 0 ? AppColors.growthGreen : AppColors.dangerRed,
                    subtitle: 'Received minus actual spent',
                  ),
                  StatCard(
                    title: 'Planning & Designing Costs',
                    value: CurrencyFormatter.format(totalPlanningExpenses),
                    icon: Icons.architecture,
                    iconColor: const Color(0xFF8B5CF6),
                    subtitle: 'Tracked strictly separate',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Policy & Accounting Notice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primaryBlue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'BuildTrack Accounting Invariant: Planning and designing charges and other charges are shown separately and excluded from the 15% construction-cost profit calculation.',
                    style: TextStyle(fontSize: 13, color: AppColors.primaryNavy),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Two-Column Section: Site Purchases vs Client Payment History
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Construction Purchases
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
                              'Construction Purchases & Expenses',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Total: ${CurrencyFormatter.format(totalConstructionExpenses)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.dangerRed),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_expenses.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text('No site expenses recorded yet for this project.', style: TextStyle(color: AppColors.secondaryText)),
                            ),
                          )
                        else
                          ..._expenses.map((e) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.shopping_bag_outlined, color: AppColors.primaryBlue),
                                title: Text(e.itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${e.category} • ${e.expenseDate} • By ${e.supervisorName ?? 'Supervisor'}'),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(CurrencyFormatter.format(e.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                                    StatusBadge(status: e.status),
                                  ],
                                ),
                              )),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),

              // Right: Client Payments Received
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
                              'Client Payment Installments',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Total: ${CurrencyFormatter.format(totalPaymentsReceived)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.growthGreen),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_payments.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text('No payments recorded yet for this project.', style: TextStyle(color: AppColors.secondaryText)),
                            ),
                          )
                        else
                          ..._payments.map((p) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.check_circle, color: AppColors.growthGreen),
                                title: Text('${CurrencyFormatter.format(p.amount)} via ${p.paymentMethod.toUpperCase()}'),
                                subtitle: Text('Date: ${p.paymentDate} • Ref: ${p.referenceNumber ?? '-'}'),
                                trailing: Text(p.paymentDate, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                              )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
