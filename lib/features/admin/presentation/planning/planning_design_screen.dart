import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/client_model.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/planning_design_cost_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class PlanningDesignScreen extends StatefulWidget {
  const PlanningDesignScreen({super.key});

  @override
  State<PlanningDesignScreen> createState() => _PlanningDesignScreenState();
}

class _PlanningDesignScreenState extends State<PlanningDesignScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<PlanningDesignCostModel> _costs = [];
  List<ClientModel> _clients = [];
  List<ProjectModel> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final costs = await _repo.getPlanningDesignCosts();
    final clients = await _repo.getClients();
    final projects = await _repo.getProjects();

    if (mounted) {
      setState(() {
        _costs = costs;
        _clients = clients;
        _projects = projects;
        _isLoading = false;
      });
    }
  }

  void _showAddCostDialog() {
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: AppDateFormatter.toIsoDate(DateTime.now()));

    String? selectedClientId = _clients.isNotEmpty ? _clients.first.id : null;
    String? selectedProjectId = _projects.isNotEmpty ? _projects.first.id : null;
    String category = 'architectural_design';
    String paymentStatus = 'pending';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final clientProjects = _projects.where((p) => p.clientId == selectedClientId).toList();
          if (selectedProjectId == null && clientProjects.isNotEmpty) {
            selectedProjectId = clientProjects.first.id;
          }

          return AlertDialog(
            title: const Text('Record Planning & Designing Cost'),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedClientId,
                      decoration: const InputDecoration(labelText: 'Client *'),
                      items: _clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (val) {
                        setDialogState(() {
                          selectedClientId = val;
                          selectedProjectId = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedProjectId,
                      decoration: const InputDecoration(labelText: 'Project *'),
                      items: clientProjects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                      onChanged: (val) => setDialogState(() => selectedProjectId = val),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(labelText: 'Category *'),
                      items: const [
                        DropdownMenuItem(value: 'architectural_design', child: Text('Architectural Design & 3D Plans')),
                        DropdownMenuItem(value: 'structural_design', child: Text('Structural Engineering Analysis')),
                        DropdownMenuItem(value: 'planning_fee', child: Text('Town Planning & Layout Fee')),
                        DropdownMenuItem(value: 'consultation', child: Text('Engineering Consultation')),
                        DropdownMenuItem(value: 'sanction_approval', child: Text('Municipal Sanction & Permits')),
                        DropdownMenuItem(value: 'other', child: Text('Other Planning Charges')),
                      ],
                      onChanged: (val) => setDialogState(() => category = val!),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Cost Amount (₹) *',
                              prefixText: '₹ ',
                              hintText: '30000',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: paymentStatus,
                            decoration: const InputDecoration(labelText: 'Payment Status'),
                            items: const [
                              DropdownMenuItem(value: 'pending', child: Text('Pending Payment')),
                              DropdownMenuItem(value: 'paid', child: Text('Paid in Full')),
                              DropdownMenuItem(value: 'partially_paid', child: Text('Partially Paid')),
                            ],
                            onChanged: (val) => setDialogState(() => paymentStatus = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dateCtrl,
                      decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Deliverables & Design Notes',
                        hintText: 'e.g. Architectural blueprint set, elevation rendering & CAD layout',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                  if (amount <= 0 || selectedClientId == null || selectedProjectId == null) return;

                  final clientObj = _clients.firstWhere((c) => c.id == selectedClientId);
                  final projObj = _projects.firstWhere((p) => p.id == selectedProjectId);

                  final newCost = PlanningDesignCostModel(
                    id: const Uuid().v4(),
                    clientId: selectedClientId!,
                    clientName: clientObj.name,
                    projectId: selectedProjectId!,
                    projectName: projObj.name,
                    costDate: dateCtrl.text.trim(),
                    category: category,
                    amount: amount,
                    paymentStatus: paymentStatus,
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  );

                  await _repo.addPlanningDesignCost(newCost);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                },
                child: const Text('Record Cost'),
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
      return const LoadingIndicator(message: 'Loading planning and designing fees...');
    }

    final totalPlanning = _costs.fold<double>(0.0, (sum, c) => sum + c.amount);
    final paidPlanning = _costs.where((c) => c.paymentStatus == 'paid').fold<double>(0.0, (sum, c) => sum + c.amount);
    final pendingPlanning = totalPlanning - paidPlanning;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Record Cost Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Planning & Designing Costs',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Architectural, structural, and municipal consultation fees (isolated from construction profit).',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Planning Fee'),
                onPressed: _showAddCostDialog,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Cards
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Total Planning & Designing Fees',
                  value: CurrencyFormatter.format(totalPlanning),
                  icon: Icons.architecture,
                  iconColor: const Color(0xFF8B5CF6),
                  subtitle: '${_costs.length} design service fees',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Fees Paid to Designers',
                  value: CurrencyFormatter.format(paidPlanning),
                  icon: Icons.check_circle_outline,
                  iconColor: AppColors.growthGreen,
                  subtitle: 'Settled architectural vouchers',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Pending Planning Invoices',
                  value: CurrencyFormatter.format(pendingPlanning),
                  icon: Icons.pending_actions,
                  iconColor: AppColors.warningOrange,
                  subtitle: 'Payable to engineers / architects',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Policy Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.rule, color: AppColors.primaryBlue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'BuildTrack Profit Formula Rule: Construction Profit is earned exclusively as 15% of agreed Construction Cost. Planning and Designing costs are tracked as dedicated professional service fees and strictly excluded from the construction profit calculation.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.primaryNavy),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Planning Costs Table
          Card(
            child: _costs.isEmpty
                ? const EmptyState(
                    title: 'No Planning or Designing Costs',
                    message: 'Click "Add Planning Fee" to record architectural, structural, or sanction fees.',
                    icon: Icons.architecture_outlined,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Project', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Service Category', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Fee Amount', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Notes', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _costs.map((c) {
                        return DataRow(
                          cells: [
                            DataCell(Text(AppDateFormatter.formatDate(c.costDate))),
                            DataCell(Text(c.projectName ?? 'Project', style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(c.clientName ?? 'Client')),
                            DataCell(Text(c.categoryDisplayName)),
                            DataCell(Text(
                              CurrencyFormatter.format(c.amount),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            )),
                            DataCell(StatusBadge(status: c.paymentStatus)),
                            DataCell(Text(c.notes ?? '-')),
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
