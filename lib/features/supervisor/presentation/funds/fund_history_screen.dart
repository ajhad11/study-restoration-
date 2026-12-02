import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../../data/models/fund_transfer_model.dart';
import '../../../../data/models/supervisor_expense_model.dart';
import '../../../../data/models/fund_return_model.dart';
import '../../../../data/models/supervisor_fund_summary_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class FundHistoryScreen extends StatefulWidget {
  const FundHistoryScreen({super.key});

  @override
  State<FundHistoryScreen> createState() => _FundHistoryScreenState();
}

class _FundHistoryScreenState extends State<FundHistoryScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  SupervisorFundSummaryModel? _summary;
  List<FundTransferModel> _transfers = [];
  List<SupervisorExpenseModel> _expenses = [];
  List<FundReturnModel> _returns = [];

  @override
  void initState() {
    super.initState();
    _loadFundLedger();
  }

  Future<void> _loadFundLedger() async {
    setState(() => _isLoading = true);
    final authState = context.read<AuthCubit>().state;
    String supervisorId = 'b0000000-0000-0000-0000-000000000001';
    if (authState is Authenticated) {
      supervisorId = authState.user.id;
    }

    final summary = await _repo.getSupervisorFundSummary(supervisorId);
    final transfers = await _repo.getSupervisorFundTransfers(supervisorId: supervisorId);
    final expenses = await _repo.getSupervisorExpenses(supervisorId: supervisorId);
    final returns = await _repo.getSupervisorFundReturns(supervisorId: supervisorId);

    if (mounted) {
      setState(() {
        _summary = summary;
        _transfers = transfers;
        _expenses = expenses;
        _returns = returns;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Loading personal fund passbook...'),
      );
    }

    final balance = _summary?.currentBalance ?? 0.0;
    final isNegative = _summary?.isNegative ?? false;

    // Combine transfers and expenses into a chronological passbook stream
    final List<_PassbookItem> passbook = [];

    for (final t in _transfers) {
      passbook.add(_PassbookItem(
        date: t.transferDate,
        title: 'Advance Received from Head Office',
        subtitle: 'Mode: ${t.paymentMethod.toUpperCase()} • Ref: ${t.referenceNumber ?? '-'}',
        amount: t.amount,
        isCredit: true,
      ));
    }

    for (final e in _expenses) {
      passbook.add(_PassbookItem(
        date: e.expenseDate,
        title: e.itemName,
        subtitle: '${e.projectName ?? 'Site'} • ${e.category}',
        amount: e.totalAmount,
        isCredit: false,
      ));
    }

    for (final r in _returns) {
      passbook.add(_PassbookItem(
        date: r.returnDate,
        title: 'Unspent Cash Returned to Company',
        subtitle: 'Handover / Deposit',
        amount: r.amount,
        isCredit: false,
      ));
    }

    passbook.sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Custodial Fund Passbook'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadFundLedger,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Passbook Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AVAILABLE CUSTODIAL BALANCE',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.format(balance),
                      style: TextStyle(
                        color: isNegative ? AppColors.warningOrange : Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _summaryCell('Total Advances', CurrencyFormatter.format(_summary?.totalTransfers)),
                        _summaryCell('Expenses Logged', CurrencyFormatter.format(_summary?.totalExpenses)),
                        _summaryCell('Cash Returned', CurrencyFormatter.format(_summary?.totalReturns)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Chronological Ledger Transactions',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.mainText),
              ),
              const SizedBox(height: 10),

              if (passbook.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No fund transactions recorded yet.', style: TextStyle(color: AppColors.secondaryText)),
                    ),
                  ),
                )
              else
                ...passbook.map((item) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 18,
                        backgroundColor: item.isCredit ? AppColors.lightGreen : AppColors.lightRed,
                        child: Icon(
                          item.isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 18,
                          color: item.isCredit ? AppColors.growthGreen : AppColors.dangerRed,
                        ),
                      ),
                      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text('${AppDateFormatter.formatDate(item.date)} • ${item.subtitle}', style: const TextStyle(fontSize: 12)),
                      trailing: Text(
                        '${item.isCredit ? '+' : '-'}${CurrencyFormatter.format(item.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: item.isCredit ? AppColors.growthGreen : AppColors.mainText,
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}

class _PassbookItem {
  final String date;
  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;

  _PassbookItem({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
  });
}
