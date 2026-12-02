import 'company_transaction_model.dart';
import 'supervisor_expense_model.dart';

class ProjectExpenseSummaryItem {
  final String projectId;
  final String projectName;
  final String clientName;
  final double agreedCost;
  final double totalSpent;
  final double budgetBalance;
  final double targetProfit;

  ProjectExpenseSummaryItem({
    required this.projectId,
    required this.projectName,
    required this.clientName,
    required this.agreedCost,
    required this.totalSpent,
    required this.budgetBalance,
    required this.targetProfit,
  });
}

class DashboardStatsModel {
  final int totalClients;
  final int activeProjects;
  final double totalConstructionCost;
  final double totalClientPaymentsReceived;
  final double totalCompanyIncome;
  final double totalCompanyExpenses;
  final double availableCompanyCashBalance;
  final double fundsIssuedToSupervisors;
  final double outstandingSupervisorFundBalances;
  final double totalPlanningAndDesigningCosts;
  final double estimatedConstructionProfit; // 15% of construction cost
  final List<CompanyTransactionModel> recentTransactions;
  final List<SupervisorExpenseModel> recentPurchases;
  final List<ProjectExpenseSummaryItem> projectExpenseSummaries;

  DashboardStatsModel({
    this.totalClients = 0,
    this.activeProjects = 0,
    this.totalConstructionCost = 0.0,
    this.totalClientPaymentsReceived = 0.0,
    this.totalCompanyIncome = 0.0,
    this.totalCompanyExpenses = 0.0,
    this.availableCompanyCashBalance = 0.0,
    this.fundsIssuedToSupervisors = 0.0,
    this.outstandingSupervisorFundBalances = 0.0,
    this.totalPlanningAndDesigningCosts = 0.0,
    this.estimatedConstructionProfit = 0.0,
    this.recentTransactions = const [],
    this.recentPurchases = const [],
    this.projectExpenseSummaries = const [],
  });
}
