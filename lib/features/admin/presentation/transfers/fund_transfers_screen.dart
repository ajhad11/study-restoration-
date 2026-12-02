import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../data/models/profile_model.dart';
import '../../../../data/models/fund_transfer_model.dart';
import '../../../../data/models/fund_return_model.dart';
import '../../../../data/models/supervisor_fund_summary_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class FundTransfersScreen extends StatefulWidget {
  const FundTransfersScreen({super.key});

  @override
  State<FundTransfersScreen> createState() => _FundTransfersScreenState();
}

class _FundTransfersScreenState extends State<FundTransfersScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ProfileModel> _supervisors = [];
  List<FundTransferModel> _transfers = [];
  List<FundReturnModel> _returns = [];
  List<SupervisorFundSummaryModel> _summaries = [];
  String _selectedSupervisorId = 'all';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final supervisors = await _repo.getSupervisors();
    final transfers = await _repo.getSupervisorFundTransfers();
    final returns = await _repo.getSupervisorFundReturns();
    final summaries = await _repo.getSupervisorFundSummaries();

    if (mounted) {
      setState(() {
        _supervisors = supervisors;
        _transfers = transfers;
        _returns = returns;
        _summaries = summaries;
        _isLoading = false;
      });
    }
  }

  List<FundTransferModel> get _filteredTransfers {
    if (_selectedSupervisorId == 'all') return _transfers;
    return _transfers.where((t) => t.supervisorId == _selectedSupervisorId).toList();
  }

  void _showNewTransferDialog() {
    final amountCtrl = TextEditingController(text: '50000'); // pre-fill with benchmark test amount ₹50,000
    final refCtrl = TextEditingController(text: 'UPI-REF-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}');
    final notesCtrl = TextEditingController(text: 'Site operational advance for materials & labor');
    final dateCtrl = TextEditingController(text: AppDateFormatter.toIsoDate(DateTime.now()));

    String? selectedSupervisorId = _supervisors.isNotEmpty ? _supervisors.first.id : null;
    String paymentMethod = 'upi';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Transfer Funds to Supervisor (Advance)'),
            content: SizedBox(
              width: 550,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lightBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'A fund transfer moves cash to supervisor custody. No project selection is required. It is NOT an expense until the supervisor records actual site purchases.',
                              style: TextStyle(fontSize: 12, color: AppColors.primaryNavy),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedSupervisorId,
                      decoration: const InputDecoration(labelText: 'Site Supervisor *'),
                      items: _supervisors.map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.fullName} (${s.employeeCode ?? 'SUP'})'),
                      )).toList(),
                      onChanged: (val) => setDialogState(() => selectedSupervisorId = val),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Transfer Amount (₹) *',
                              prefixText: '₹ ',
                              hintText: '50000',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Transfer Date',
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
                            value: paymentMethod,
                            decoration: const InputDecoration(labelText: 'Payment Mode'),
                            items: const [
                              DropdownMenuItem(value: 'upi', child: Text('UPI (GPay / PhonePe)')),
                              DropdownMenuItem(value: 'bank_transfer', child: Text('Bank Transfer (NEFT/IMPS)')),
                              DropdownMenuItem(value: 'cheque', child: Text('Cheque')),
                              DropdownMenuItem(value: 'cash', child: Text('Cash Handover')),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => paymentMethod = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: refCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Transaction Reference',
                              hintText: 'e.g. UPI-REF-938210492',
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
                        labelText: 'Transfer Notes & Instructions',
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
                  if (amount <= 0 || selectedSupervisorId == null) return;

                  final supObj = _supervisors.firstWhere((s) => s.id == selectedSupervisorId);

                  final transfer = FundTransferModel(
                    id: const Uuid().v4(),
                    supervisorId: selectedSupervisorId!,
                    supervisorName: supObj.fullName,
                    transferDate: dateCtrl.text.trim(),
                    amount: amount,
                    paymentMethod: paymentMethod,
                    referenceNumber: refCtrl.text.trim().isEmpty ? null : refCtrl.text.trim(),
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  );

                  await _repo.addSupervisorFundTransfer(transfer);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                },
                child: const Text('Execute Transfer'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRecordReturnDialog() {
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: AppDateFormatter.toIsoDate(DateTime.now()));
    String? selectedSupervisorId = _supervisors.isNotEmpty ? _supervisors.first.id : null;
    String paymentMethod = 'cash';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Record Unspent Cash Returned by Supervisor'),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedSupervisorId,
                      decoration: const InputDecoration(labelText: 'Site Supervisor *'),
                      items: _supervisors.map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.fullName} (${s.employeeCode ?? 'SUP'})'),
                      )).toList(),
                      onChanged: (val) => setDialogState(() => selectedSupervisorId = val),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Returned Amount (₹) *', prefixText: '₹ '),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration: const InputDecoration(labelText: 'Date'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'Notes / Reason for Return'),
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
                  if (amount <= 0 || selectedSupervisorId == null) return;
                  final supObj = _supervisors.firstWhere((s) => s.id == selectedSupervisorId);

                  final fundReturn = FundReturnModel(
                    id: const Uuid().v4(),
                    supervisorId: selectedSupervisorId!,
                    supervisorName: supObj.fullName,
                    returnDate: dateCtrl.text.trim(),
                    amount: amount,
                    paymentMethod: paymentMethod,
                    referenceNumber: refCtrl.text.trim().isEmpty ? null : refCtrl.text.trim(),
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  );

                  await _repo.addSupervisorFundReturn(fundReturn);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                },
                child: const Text('Record Return'),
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
      return const LoadingIndicator(message: 'Loading fund transfers & ledger balances...');
    }

    final totalTransfers = _transfers.fold<double>(0.0, (sum, t) => sum + t.amount);
    final totalOutstanding = _summaries.fold<double>(0.0, (sum, s) => sum + s.currentBalance);
    final hasNegativeBalance = _summaries.any((s) => s.isNegative);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Supervisor Fund Transfers & Passbook',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Balance = Funds Received − Expenses Accounted For − Cash Returned + Adjustments',
                    style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('Record Cash Returned'),
                    onPressed: _showRecordReturnDialog,
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.send, size: 16),
                    label: const Text('Transfer Funds'),
                    onPressed: _showNewTransferDialog,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Anomaly Flag Banner for Negative Balances
          if (hasNegativeBalance)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightRed,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.dangerRed.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppColors.dangerRed),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Audit Alert: One or more supervisors currently have a negative outstanding balance (overspent beyond issued advances). Please review their recorded expenses or issue an advance transfer.',
                      style: TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          // Metric Cards
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Total Funds Transferred to Supervisors',
                  value: CurrencyFormatter.format(totalTransfers),
                  icon: Icons.send_time_extension,
                  iconColor: AppColors.primaryBlue,
                  subtitle: '${_transfers.length} transfers issued',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Current Outstanding Custodial Balance',
                  value: CurrencyFormatter.format(totalOutstanding),
                  icon: Icons.account_balance_wallet,
                  iconColor: AppColors.warningOrange,
                  subtitle: 'Unspent advances with site supervisors',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCard(
                  title: 'Unspent Cash Returned to Company',
                  value: CurrencyFormatter.format(_returns.fold<double>(0.0, (s, r) => s + r.amount)),
                  icon: Icons.keyboard_return,
                  iconColor: AppColors.growthGreen,
                  subtitle: '${_returns.length} return refunds recorded',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Live Supervisor Balances Ledger Summary Table
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Supervisor Fund Balances Ledger (Real-Time)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.background),
                      columns: const [
                        DataColumn(label: Text('Supervisor', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Code', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Total Received (+)', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Expenses Logged (-)', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Cash Returned (-)', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Adjustments (+/-)', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Outstanding Balance', style: TextStyle(fontWeight: FontWeight.w600))),
                        DataColumn(label: Text('Audit Status', style: TextStyle(fontWeight: FontWeight.w600))),
                      ],
                      rows: _summaries.map((summary) {
                        return DataRow(
                          cells: [
                            DataCell(Text(summary.supervisorName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(summary.employeeCode ?? '-')),
                            DataCell(Text(CurrencyFormatter.format(summary.totalTransfers))),
                            DataCell(Text(CurrencyFormatter.format(summary.totalExpenses))),
                            DataCell(Text(CurrencyFormatter.format(summary.totalReturns))),
                            DataCell(Text(CurrencyFormatter.format(summary.totalAdjustments))),
                            DataCell(Text(
                              CurrencyFormatter.format(summary.currentBalance),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: summary.isNegative ? AppColors.dangerRed : AppColors.mainText,
                              ),
                            )),
                            DataCell(
                              summary.isNegative
                                  ? const Chip(
                                      label: Text('OVERSPENT / DEFICIT', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                      backgroundColor: AppColors.dangerRed,
                                    )
                                  : const Chip(
                                      label: Text('RECONCILED', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                      backgroundColor: AppColors.growthGreen,
                                    ),
                            ),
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

          // Transfer Transaction Records Table
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Transfers History Register', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  if (_filteredTransfers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No fund transfers recorded yet', style: TextStyle(color: AppColors.secondaryText)),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(AppColors.background),
                        columns: const [
                          DataColumn(label: Text('Transfer Date', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Supervisor', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Amount Transferred', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Reference No.', style: TextStyle(fontWeight: FontWeight.w600))),
                          DataColumn(label: Text('Notes', style: TextStyle(fontWeight: FontWeight.w600))),
                        ],
                        rows: _filteredTransfers.map((t) {
                          return DataRow(
                            cells: [
                              DataCell(Text(AppDateFormatter.formatDate(t.transferDate))),
                              DataCell(Text(t.supervisorName ?? 'Supervisor', style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(Text(
                                CurrencyFormatter.format(t.amount),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                              )),
                              DataCell(Text(t.paymentMethod.toUpperCase())),
                              DataCell(Text(t.referenceNumber ?? '-')),
                              DataCell(Text(t.notes ?? '-')),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
