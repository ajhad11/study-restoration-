class SupervisorFundSummaryModel {
  final String supervisorId;
  final String supervisorName;
  final String? employeeCode;
  final bool isActive;
  final double totalTransfers;
  final double totalExpenses;
  final double totalReturns;
  final double totalAdjustments;
  final double currentBalance;
  final bool isNegative;

  SupervisorFundSummaryModel({
    required this.supervisorId,
    required this.supervisorName,
    this.employeeCode,
    this.isActive = true,
    required this.totalTransfers,
    required this.totalExpenses,
    required this.totalReturns,
    required this.totalAdjustments,
    required this.currentBalance,
    required this.isNegative,
  });

  factory SupervisorFundSummaryModel.fromData({
    required String supervisorId,
    required String supervisorName,
    String? employeeCode,
    bool isActive = true,
    double totalTransfers = 0.0,
    double totalExpenses = 0.0,
    double totalReturns = 0.0,
    double totalAdjustments = 0.0,
  }) {
    final balance = totalTransfers - totalExpenses - totalReturns + totalAdjustments;
    return SupervisorFundSummaryModel(
      supervisorId: supervisorId,
      supervisorName: supervisorName,
      employeeCode: employeeCode,
      isActive: isActive,
      totalTransfers: totalTransfers,
      totalExpenses: totalExpenses,
      totalReturns: totalReturns,
      totalAdjustments: totalAdjustments,
      currentBalance: balance,
      isNegative: balance < 0,
    );
  }

  factory SupervisorFundSummaryModel.fromJson(Map<String, dynamic> json) {
    final transfers = (json['total_transfers'] as num?)?.toDouble() ?? 0.0;
    final expenses = (json['total_expenses'] as num?)?.toDouble() ?? 0.0;
    final returns = (json['total_returns'] as num?)?.toDouble() ?? 0.0;
    final adjustments = (json['total_adjustments'] as num?)?.toDouble() ?? 0.0;
    final balance = (json['current_balance'] as num?)?.toDouble() ??
        (transfers - expenses - returns + adjustments);

    return SupervisorFundSummaryModel(
      supervisorId: (json['supervisor_id'] as String?) ?? '',
      supervisorName: (json['supervisor_name'] as String?) ?? 'Supervisor',
      employeeCode: json['employee_code'] as String?,
      isActive: (json['is_active'] as bool?) ?? true,
      totalTransfers: transfers,
      totalExpenses: expenses,
      totalReturns: returns,
      totalAdjustments: adjustments,
      currentBalance: balance,
      isNegative: balance < 0 || ((json['is_negative'] as bool?) ?? false),
    );
  }
}
