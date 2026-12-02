import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/models/client_model.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/client_payment_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class ClientPaymentsScreen extends StatefulWidget {
  const ClientPaymentsScreen({super.key});

  @override
  State<ClientPaymentsScreen> createState() => _ClientPaymentsScreenState();
}

class _ClientPaymentsScreenState extends State<ClientPaymentsScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ClientPaymentModel> _payments = [];
  List<ClientModel> _clients = [];
  List<ProjectModel> _projects = [];
  String _selectedClientId = 'all';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final payments = await _repo.getClientPayments();
    final clients = await _repo.getClients();
    final projects = await _repo.getProjects();

    if (mounted) {
      setState(() {
        _payments = payments;
        _clients = clients;
        _projects = projects;
        _isLoading = false;
      });
    }
  }

  List<ClientPaymentModel> get _filteredPayments {
    if (_selectedClientId == 'all') return _payments;
    return _payments.where((p) => p.clientId == _selectedClientId).toList();
  }

  void _showRecordPaymentDialog() {
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: AppDateFormatter.toIsoDate(DateTime.now()));

    String? selectedClientId = _clients.isNotEmpty ? _clients.first.id : null;
    String? selectedProjectId;
    String selectedMethod = 'bank_transfer';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final clientProjects = _projects.where((p) => p.clientId == selectedClientId).toList();
          if (selectedProjectId == null && clientProjects.isNotEmpty) {
            selectedProjectId = clientProjects.first.id;
          }

          return AlertDialog(
            title: const Text('Record Client Payment'),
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
                      decoration: const InputDecoration(labelText: 'Project (Optional / Specific Build)'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('General Account / Advance')),
                        ...clientProjects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))),
                      ],
                      onChanged: (val) => setDialogState(() => selectedProjectId = val),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount Received (₹) *',
                              prefixText: '₹ ',
                              hintText: '500000',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Payment Date (YYYY-MM-DD)',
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
                            value: selectedMethod,
                            decoration: const InputDecoration(labelText: 'Payment Method'),
                            items: const [
                              DropdownMenuItem(value: 'bank_transfer', child: Text('Bank Transfer (NEFT/RTGS)')),
                              DropdownMenuItem(value: 'cheque', child: Text('Cheque')),
                              DropdownMenuItem(value: 'upi', child: Text('UPI / Net Banking')),
                              DropdownMenuItem(value: 'cash', child: Text('Cash')),
                              DropdownMenuItem(value: 'other', child: Text('Other')),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => selectedMethod = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: refCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Reference / Cheque No.',
                              hintText: 'e.g. HDFC-938102',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes / Milestone Description',
                        hintText: 'e.g. Foundation slab completion installment',
                      ),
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
                  if (amount <= 0 || selectedClientId == null) return;

                  final clientObj = _clients.firstWhere((c) => c.id == selectedClientId);
                  ProjectModel? projObj;
                  if (selectedProjectId != null) {
                    projObj = _projects.firstWhere((p) => p.id == selectedProjectId);
                  }

                  final newPayment = ClientPaymentModel(
                    id: const Uuid().v4(),
                    clientId: selectedClientId!,
                    clientName: clientObj.name,
                    projectId: selectedProjectId,
                    projectName: projObj?.name,
                    paymentDate: dateCtrl.text.trim(),
                    amount: amount,
                    paymentMethod: selectedMethod,
                    referenceNumber: refCtrl.text.trim().isEmpty ? null : refCtrl.text.trim(),
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  );

                  await _repo.addClientPayment(newPayment);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                },
                child: const Text('Record Payment'),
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
      return const LoadingIndicator(message: 'Loading client payments ledger...');
    }

    final totalReceipts = _payments.fold<double>(0.0, (sum, p) => sum + p.amount);
    final totalAgreedConstruction = _projects.fold<double>(0.0, (sum, p) => sum + p.agreedConstructionCost);
    final totalReceivable = (totalAgreedConstruction - totalReceipts) > 0
        ? (totalAgreedConstruction - totalReceipts)
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Record Payment Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Client Payment Management',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Record client payment receipts, track installment schedules, and monitor receivables.',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Record Payment'),
                onPressed: _showRecordPaymentDialog,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // High-Level Metrics
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Total Company-Wide Client Receipts',
                  value: CurrencyFormatter.format(totalReceipts),
                  icon: Icons.payments,
                  iconColor: AppColors.growthGreen,
                  subtitle: '${_payments.length} transactions recorded',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Total Agreed Construction Contract',
                  value: CurrencyFormatter.format(totalAgreedConstruction),
                  icon: Icons.gavel,
                  iconColor: AppColors.primaryNavy,
                  subtitle: '${_projects.length} ongoing & completed sites',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Outstanding Construction Receivable',
                  value: CurrencyFormatter.format(totalReceivable),
                  icon: Icons.pending_actions,
                  iconColor: AppColors.warningOrange,
                  subtitle: 'Pending collection from clients',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Client Filter Selector
          Row(
            children: [
              const Text('Filter by Client: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(width: 12),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedClientId,
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('All Clients')),
                      ..._clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedClientId = val);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Payments Master Table
          Card(
            child: _filteredPayments.isEmpty
                ? const EmptyState(
                    title: 'No Payments Recorded',
                    message: 'Click "Record Payment" to log inward funds received from a client.',
                    icon: Icons.payments_outlined,
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Project', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Amount Received', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Reference No.', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Notes', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _filteredPayments.map((pay) {
                        return DataRow(
                          cells: [
                            DataCell(Text(AppDateFormatter.formatDate(pay.paymentDate))),
                            DataCell(Text(pay.clientName ?? 'Client', style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(pay.projectName ?? 'General Advance')),
                            DataCell(Text(
                              CurrencyFormatter.format(pay.amount),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.growthGreen),
                            )),
                            DataCell(Chip(
                              label: Text(pay.paymentMethod.toUpperCase(), style: const TextStyle(fontSize: 10)),
                              backgroundColor: AppColors.lightBlue,
                            )),
                            DataCell(Text(pay.referenceNumber ?? '-')),
                            DataCell(Text(pay.notes ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis)),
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
