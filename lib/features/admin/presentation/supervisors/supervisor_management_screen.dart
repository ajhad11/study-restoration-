import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../data/models/profile_model.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/models/supervisor_fund_summary_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class SupervisorManagementScreen extends StatefulWidget {
  const SupervisorManagementScreen({super.key});

  @override
  State<SupervisorManagementScreen> createState() => _SupervisorManagementScreenState();
}

class _SupervisorManagementScreenState extends State<SupervisorManagementScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ProfileModel> _supervisors = [];
  List<ProjectModel> _projects = [];
  List<SupervisorFundSummaryModel> _fundSummaries = [];
  List<SupervisorExpenseModel> _allExpenses = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final supervisors = await _repo.getSupervisors();
    final projects = await _repo.getProjects();
    final summaries = await _repo.getSupervisorFundSummaries();
    final expenses = await _repo.getSupervisorExpenses();

    if (mounted) {
      setState(() {
        _supervisors = supervisors;
        _projects = projects;
        _fundSummaries = summaries;
        _allExpenses = expenses;
        _isLoading = false;
      });
    }
  }

  void _showAddEditSupervisorDialog([ProfileModel? supervisor]) {
    final nameCtrl = TextEditingController(text: supervisor?.fullName ?? '');
    final emailCtrl = TextEditingController(text: supervisor?.email ?? '');
    final phoneCtrl = TextEditingController(text: supervisor?.phone ?? '');
    final codeCtrl = TextEditingController(text: supervisor?.employeeCode ?? 'BT-SUP-00${_supervisors.length + 1}');
    final isEditing = supervisor != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'Edit Supervisor' : 'Register New Site Supervisor'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *', hintText: 'e.g. Vikas Patel'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Login Email *', hintText: 'supervisor@buildtrack.in'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number', hintText: '+91 9876543210'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Employee Code', hintText: 'BT-SUP-001'),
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
              if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) return;
              final sup = ProfileModel(
                id: supervisor?.id ?? const Uuid().v4(),
                email: emailCtrl.text.trim(),
                fullName: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                employeeCode: codeCtrl.text.trim().isEmpty ? null : codeCtrl.text.trim(),
                role: 'supervisor',
                isActive: true,
              );

              if (isEditing) {
                await _repo.updateSupervisor(sup);
              } else {
                await _repo.addSupervisor(sup);
              }

              if (ctx.mounted) Navigator.pop(ctx);
              _loadData();
            },
            child: Text(isEditing ? 'Save Changes' : 'Register Supervisor'),
          ),
        ],
      ),
    );
  }

  void _showSupervisorLedgerDialog(ProfileModel supervisor) {
    final summary = _fundSummaries.firstWhere(
      (s) => s.supervisorId == supervisor.id,
      orElse: () => SupervisorFundSummaryModel.fromData(supervisorId: supervisor.id, supervisorName: supervisor.fullName),
    );

    final supervisorExpenses = _allExpenses.where((e) => e.supervisorId == supervisor.id).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.account_balance_wallet, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            Text('Fund Ledger — ${supervisor.fullName}'),
          ],
        ),
        content: SizedBox(
          width: 700,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Balances Summary Grid
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Funds Received', style: TextStyle(fontSize: 11, color: AppColors.primaryBlue)),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(summary.totalTransfers), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.lightRed, borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Accounted Expenses', style: TextStyle(fontSize: 11, color: AppColors.dangerRed)),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(summary.totalExpenses), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: summary.isNegative ? AppColors.lightRed : AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              summary.isNegative ? 'Deficit / Overspent' : 'Outstanding Balance',
                              style: TextStyle(
                                fontSize: 11,
                                color: summary.isNegative ? AppColors.dangerRed : AppColors.growthGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyFormatter.format(summary.currentBalance),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: summary.isNegative ? AppColors.dangerRed : AppColors.growthGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                const Text('Recent Site Purchases Recorded by this Supervisor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                if (supervisorExpenses.isEmpty)
                  const Text('No purchases recorded by this supervisor yet.', style: TextStyle(color: AppColors.secondaryText))
                else
                  ...supervisorExpenses.map((exp) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.shopping_bag_outlined, color: AppColors.primaryBlue),
                        title: Text(exp.itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${exp.projectName ?? 'Site'} • ${exp.expenseDate} • ${exp.category}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(CurrencyFormatter.format(exp.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                            StatusBadge(status: exp.status),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading supervisors directory...');
    }

    final filtered = _supervisors.where((s) {
      final q = _searchQuery.toLowerCase();
      return s.fullName.toLowerCase().contains(q) ||
          (s.employeeCode != null && s.employeeCode!.toLowerCase().contains(q)) ||
          s.email.toLowerCase().contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Add Supervisor Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Supervisor Management',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage site supervisors, employee codes, project assignments, and fund balances.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Add Supervisor'),
                onPressed: () => _showAddEditSupervisorDialog(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Search Bar
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search supervisors by name, employee code, or email...',
                  prefixIcon: Icon(Icons.search, color: AppColors.secondaryText),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Supervisors Table
          Card(
            child: filtered.isEmpty
                ? const EmptyState(
                    title: 'No Supervisors Found',
                    message: 'Click "Add Supervisor" to register your first site supervisor.',
                    icon: Icons.badge_outlined,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Supervisor', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Employee Code', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Phone', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Assigned Projects', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Outstanding Fund Balance', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: filtered.map((sup) {
                        final assignedPrjs = _projects.where((p) => p.assignedSupervisorIds.contains(sup.id)).toList();
                        final summary = _fundSummaries.firstWhere(
                          (s) => s.supervisorId == sup.id,
                          orElse: () => SupervisorFundSummaryModel.fromData(supervisorId: sup.id, supervisorName: sup.fullName),
                        );

                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.primaryNavy,
                                    child: Text(
                                      sup.fullName[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(sup.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text(sup.email, style: const TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(sup.employeeCode ?? '-')),
                            DataCell(Text(sup.phone ?? '-')),
                            DataCell(
                              Wrap(
                                spacing: 4,
                                children: assignedPrjs.map((p) => Chip(
                                  label: Text(p.name, style: const TextStyle(fontSize: 10)),
                                  padding: EdgeInsets.zero,
                                )).toList(),
                              ),
                            ),
                            DataCell(
                              Text(
                                CurrencyFormatter.format(summary.currentBalance),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: summary.isNegative ? AppColors.dangerRed : AppColors.mainText,
                                ),
                              ),
                            ),
                            DataCell(StatusBadge(status: sup.isActive ? 'active' : 'inactive')),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.account_balance_wallet, size: 18, color: AppColors.primaryBlue),
                                    tooltip: 'View Fund Ledger & Purchases',
                                    onPressed: () => _showSupervisorLedgerDialog(sup),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18, color: AppColors.secondaryText),
                                    tooltip: 'Edit Supervisor',
                                    onPressed: () => _showAddEditSupervisorDialog(sup),
                                  ),
                                ],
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
