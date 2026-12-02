import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../data/models/client_model.dart';
import '../../../../data/models/profile_model.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';
import 'project_financial_detail_screen.dart';

class ProjectManagementScreen extends StatefulWidget {
  const ProjectManagementScreen({super.key});

  @override
  State<ProjectManagementScreen> createState() => _ProjectManagementScreenState();
}

class _ProjectManagementScreenState extends State<ProjectManagementScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ProjectModel> _projects = [];
  List<ClientModel> _clients = [];
  List<ProfileModel> _supervisors = [];
  String _searchQuery = '';
  String _selectedStatusFilter = 'all';
  ProjectModel? _viewingFinancialsProject;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final projects = await _repo.getProjects();
    final clients = await _repo.getClients();
    final supervisors = await _repo.getSupervisors();

    if (mounted) {
      setState(() {
        _projects = projects;
        _clients = clients;
        _supervisors = supervisors;
        _isLoading = false;
      });
    }
  }

  List<ProjectModel> get _filteredProjects {
    return _projects.where((p) {
      final matchesSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (p.clientName != null && p.clientName!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (p.siteAddress != null && p.siteAddress!.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesStatus = _selectedStatusFilter == 'all' || p.status == _selectedStatusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _showAddEditProjectDialog([ProjectModel? project]) {
    final nameCtrl = TextEditingController(text: project?.name ?? '');
    final siteCtrl = TextEditingController(text: project?.siteAddress ?? '');
    final agreedCostCtrl = TextEditingController(
      text: project != null ? project.agreedConstructionCost.toStringAsFixed(0) : '',
    );
    final planningCostCtrl = TextEditingController(
      text: project != null ? project.planningDesigningCharges.toStringAsFixed(0) : '0',
    );
    final otherChargesCtrl = TextEditingController(
      text: project != null ? project.otherCharges.toStringAsFixed(0) : '0',
    );
    final notesCtrl = TextEditingController(text: project?.notes ?? '');

    String? selectedClientId = project?.clientId ?? (_clients.isNotEmpty ? _clients.first.id : null);
    String selectedStatus = project?.status ?? 'in_progress';
    List<String> assignedSupervisors = List.from(project?.assignedSupervisorIds ?? []);

    final isEditing = project != null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Construction Project' : 'Create New Construction Project'),
            content: SizedBox(
              width: 650,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Project Name *', hintText: 'e.g. Nair Residence Villa'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedClientId,
                      decoration: const InputDecoration(labelText: 'Client *'),
                      items: _clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (val) => setDialogState(() => selectedClientId = val),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: siteCtrl,
                      decoration: const InputDecoration(labelText: 'Site Address', hintText: 'e.g. Plot 42, Riverview Enclave, Kochi'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: agreedCostCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Agreed Construction Cost (₹) *',
                              hintText: '1000000',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: planningCostCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Planning & Designing Charges (₹)',
                              hintText: '50000',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: otherChargesCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Other Additional Charges (₹)',
                              hintText: '0',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedStatus,
                            decoration: const InputDecoration(labelText: 'Status'),
                            items: const [
                              DropdownMenuItem(value: 'planning', child: Text('Planning')),
                              DropdownMenuItem(value: 'in_progress', child: Text('In Progress')),
                              DropdownMenuItem(value: 'on_hold', child: Text('On Hold')),
                              DropdownMenuItem(value: 'completed', child: Text('Completed')),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => selectedStatus = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Assign Site Supervisors:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: _supervisors.map((sup) {
                        final isAssigned = assignedSupervisors.contains(sup.id);
                        return FilterChip(
                          label: Text('${sup.fullName} (${sup.employeeCode ?? 'SUP'})'),
                          selected: isAssigned,
                          onSelected: (selected) {
                            setDialogState(() {
                              if (selected) {
                                assignedSupervisors.add(sup.id);
                              } else {
                                assignedSupervisors.remove(sup.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Project Notes & Scope'),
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
                  if (nameCtrl.text.trim().isEmpty || selectedClientId == null) return;
                  final cost = double.tryParse(agreedCostCtrl.text.trim()) ?? 0.0;
                  final planCost = double.tryParse(planningCostCtrl.text.trim()) ?? 0.0;
                  final otherCost = double.tryParse(otherChargesCtrl.text.trim()) ?? 0.0;

                  final clientObj = _clients.firstWhere((c) => c.id == selectedClientId);

                  final newProj = ProjectModel(
                    id: project?.id ?? const Uuid().v4(),
                    name: nameCtrl.text.trim(),
                    clientId: selectedClientId!,
                    clientName: clientObj.name,
                    siteAddress: siteCtrl.text.trim().isEmpty ? null : siteCtrl.text.trim(),
                    status: selectedStatus,
                    agreedConstructionCost: cost,
                    planningDesigningCharges: planCost,
                    otherCharges: otherCost,
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                    assignedSupervisorIds: assignedSupervisors,
                  );

                  if (isEditing) {
                    await _repo.updateProject(newProj, assignedSupervisors);
                  } else {
                    await _repo.addProject(newProj, assignedSupervisors);
                  }

                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                },
                child: Text(isEditing ? 'Save Changes' : 'Create Project'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_viewingFinancialsProject != null) {
      return ProjectFinancialDetailScreen(
        project: _viewingFinancialsProject!,
        onBack: () => setState(() => _viewingFinancialsProject = null),
      );
    }

    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading construction projects...');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Create Project Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Construction Projects',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track construction contracts, supervisor assignments, budgets, and 15% profit.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Project'),
                onPressed: () => _showAddEditProjectDialog(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filters Bar: Search & Status Dropdown
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search projects by name, client, or site address...',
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
              ),
              const SizedBox(width: 16),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatusFilter,
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Statuses')),
                      DropdownMenuItem(value: 'in_progress', child: Text('In Progress')),
                      DropdownMenuItem(value: 'planning', child: Text('Planning')),
                      DropdownMenuItem(value: 'completed', child: Text('Completed')),
                      DropdownMenuItem(value: 'on_hold', child: Text('On Hold')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStatusFilter = val);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Projects Table
          Card(
            child: _filteredProjects.isEmpty
                ? const EmptyState(
                    title: 'No Projects Found',
                    message: 'Click "New Project" to create a project and assign supervisors.',
                    icon: Icons.apartment_outlined,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Project Name', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Site Address', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Agreed Cost', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Target 15% Profit', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _filteredProjects.map((project) {
                        return DataRow(
                          cells: [
                            DataCell(
                              InkWell(
                                onTap: () => setState(() => _viewingFinancialsProject = project),
                                child: Text(
                                  project.name,
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                                ),
                              ),
                            ),
                            DataCell(Text(project.clientName ?? 'Client')),
                            DataCell(Text(project.siteAddress ?? '-')),
                            DataCell(StatusBadge(status: project.status)),
                            DataCell(Text(CurrencyFormatter.format(project.agreedConstructionCost), style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(
                              CurrencyFormatter.format(project.targetProfit15Percent),
                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.growthGreen),
                            )),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.analytics_outlined, size: 18, color: AppColors.primaryBlue),
                                    tooltip: 'Dedicated Financial Statement',
                                    onPressed: () => setState(() => _viewingFinancialsProject = project),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18, color: AppColors.secondaryText),
                                    tooltip: 'Edit Project',
                                    onPressed: () => _showAddEditProjectDialog(project),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.archive_outlined, size: 18, color: AppColors.dangerRed),
                                    tooltip: 'Archive Project',
                                    onPressed: () async {
                                      await _repo.archiveProject(project.id, true);
                                      _loadData();
                                    },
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
