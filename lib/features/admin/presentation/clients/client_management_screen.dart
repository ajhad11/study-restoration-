import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/client_model.dart';
import '../../../../data/models/client_payment_model.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class ClientManagementScreen extends StatefulWidget {
  const ClientManagementScreen({super.key});

  @override
  State<ClientManagementScreen> createState() => _ClientManagementScreenState();
}

class _ClientManagementScreenState extends State<ClientManagementScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ClientModel> _clients = [];
  List<ProjectModel> _projects = [];
  List<ClientPaymentModel> _payments = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoading = true);
    final clients = await _repo.getClients();
    final projects = await _repo.getProjects();
    final payments = await _repo.getClientPayments();

    if (mounted) {
      setState(() {
        _clients = clients;
        _projects = projects;
        _payments = payments;
        _isLoading = false;
      });
    }
  }

  List<ClientModel> get _filteredClients {
    if (_searchQuery.isEmpty) return _clients;
    return _clients.where((c) {
      final q = _searchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          (c.phone != null && c.phone!.contains(q)) ||
          (c.email != null && c.email!.toLowerCase().contains(q));
    }).toList();
  }

  void _showAddEditClientDialog([ClientModel? client]) {
    final nameCtrl = TextEditingController(text: client?.name ?? '');
    final phoneCtrl = TextEditingController(text: client?.phone ?? '');
    final emailCtrl = TextEditingController(text: client?.email ?? '');
    final addressCtrl = TextEditingController(text: client?.address ?? '');
    final notesCtrl = TextEditingController(text: client?.notes ?? '');
    final isEditing = client != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'Edit Client' : 'Add New Client'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Client Name *', hintText: 'e.g. Dr. Rajan Nair'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number', hintText: '+91 9876543210'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email Address', hintText: 'client@example.com'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Site / Billing Address'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes & Preferences'),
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
              if (nameCtrl.text.trim().isEmpty) return;
              final newClient = ClientModel(
                id: client?.id ?? const Uuid().v4(),
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                email: emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
                address: addressCtrl.text.trim().isEmpty ? null : addressCtrl.text.trim(),
                notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
              );

              if (isEditing) {
                await _repo.updateClient(newClient);
              } else {
                await _repo.addClient(newClient);
              }

              if (ctx.mounted) Navigator.pop(ctx);
              _loadClients();
            },
            child: Text(isEditing ? 'Save Changes' : 'Create Client'),
          ),
        ],
      ),
    );
  }

  void _showFinancialStatementDialog(ClientModel client) {
    final clientProjects = _projects.where((p) => p.clientId == client.id).toList();
    final clientPayments = _payments.where((p) => p.clientId == client.id).toList();

    final totalAgreed = clientProjects.fold<double>(0.0, (sum, p) => sum + p.agreedConstructionCost);
    final totalPaid = clientPayments.fold<double>(0.0, (sum, p) => sum + p.amount);
    final balanceReceivable = (totalAgreed - totalPaid) > 0 ? (totalAgreed - totalPaid) : 0.0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.account_balance, color: AppColors.primaryNavy),
            const SizedBox(width: 8),
            Text('Financial Statement — ${client.name}'),
          ],
        ),
        content: SizedBox(
          width: 700,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Agreed Cost', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(totalAgreed), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Received', style: TextStyle(fontSize: 12, color: AppColors.growthGreen)),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(totalPaid), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.growthGreen)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: balanceReceivable > 0 ? AppColors.lightOrange : AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Balance Receivable', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                            const SizedBox(height: 4),
                            Text(CurrencyFormatter.format(balanceReceivable), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Projects List
                const Text('Associated Projects', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                if (clientProjects.isEmpty)
                  const Text('No projects linked yet', style: TextStyle(color: AppColors.secondaryText))
                else
                  ...clientProjects.map((p) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.apartment, size: 20, color: AppColors.primaryBlue),
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(p.siteAddress ?? 'Site address not specified'),
                        trailing: Text(CurrencyFormatter.format(p.agreedConstructionCost), style: const TextStyle(fontWeight: FontWeight.w600)),
                      )),
                const Divider(height: 32),

                // Payments History
                const Text('Payment Receipts History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                if (clientPayments.isEmpty)
                  const Text('No payments recorded yet', style: TextStyle(color: AppColors.secondaryText))
                else
                  ...clientPayments.map((pay) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.check_circle, size: 20, color: AppColors.growthGreen),
                        title: Text('${CurrencyFormatter.format(pay.amount)} via ${pay.paymentMethod.toUpperCase()}'),
                        subtitle: Text('Date: ${pay.paymentDate} • Ref: ${pay.referenceNumber ?? '-'}'),
                        trailing: pay.projectName != null ? Chip(label: Text(pay.projectName!, style: const TextStyle(fontSize: 10))) : null,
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
      return const LoadingIndicator(message: 'Loading clients directory...');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Add Client Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Client Management',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage clients, contact profiles, project assignments, and payment histories.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Client'),
                onPressed: () => _showAddEditClientDialog(),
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
                  hintText: 'Search clients by name, phone, or email...',
                  prefixIcon: Icon(Icons.search, color: AppColors.secondaryText),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
                onChanged: (val) {
                  setState(() => _searchQuery = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Clients Data Table
          Card(
            child: _filteredClients.isEmpty
                ? const EmptyState(
                    title: 'No Clients Found',
                    message: 'Click "Add Client" to register your first construction client.',
                    icon: Icons.people_outline,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Client Name', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Phone', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Active Projects', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Total Received', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _filteredClients.map((client) {
                        final clientPrjs = _projects.where((p) => p.clientId == client.id).toList();
                        final clientPays = _payments.where((p) => p.clientId == client.id).toList();
                        final totalReceived = clientPays.fold<double>(0.0, (sum, p) => sum + p.amount);

                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.primaryNavy,
                                    child: Text(
                                      client.name[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(client.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            DataCell(Text(client.phone ?? '-')),
                            DataCell(Text(client.email ?? '-')),
                            DataCell(Chip(
                              label: Text('${clientPrjs.length} Projects', style: const TextStyle(fontSize: 11)),
                              backgroundColor: AppColors.lightBlue,
                            )),
                            DataCell(Text(CurrencyFormatter.format(totalReceived), style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.receipt_long, size: 18, color: AppColors.primaryBlue),
                                    tooltip: 'Financial Statement',
                                    onPressed: () => _showFinancialStatementDialog(client),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18, color: AppColors.secondaryText),
                                    tooltip: 'Edit Client',
                                    onPressed: () => _showAddEditClientDialog(client),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.archive_outlined, size: 18, color: AppColors.dangerRed),
                                    tooltip: 'Archive Client',
                                    onPressed: () async {
                                      await _repo.archiveClient(client.id, true);
                                      _loadClients();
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
