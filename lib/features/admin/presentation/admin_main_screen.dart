import 'package:flutter/material.dart';
import 'admin_shell.dart';
import 'dashboard/admin_dashboard_screen.dart';
import 'clients/client_management_screen.dart';
import 'projects/project_management_screen.dart';
import 'supervisors/supervisor_management_screen.dart';
import 'payments/client_payments_screen.dart';
import 'accounts/company_accounts_screen.dart';
import 'transfers/fund_transfers_screen.dart';
import 'expenses/admin_expenses_screen.dart';
import 'planning/planning_design_screen.dart';
import 'reports/reports_screen.dart';
import 'settings/settings_screen.dart';

class AdminMainScreen extends StatefulWidget {
  final int initialIndex;

  const AdminMainScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onDestinationSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    switch (_currentIndex) {
      case 0:
        child = AdminDashboardScreen(
          onNavigateToProjects: () => _onDestinationSelected(2),
          onNavigateToExpenses: () => _onDestinationSelected(7),
          onNavigateToTransfers: () => _onDestinationSelected(6),
        );
        break;
      case 1:
        child = const ClientManagementScreen();
        break;
      case 2:
        child = const ProjectManagementScreen();
        break;
      case 3:
        child = const SupervisorManagementScreen();
        break;
      case 4:
        child = const ClientPaymentsScreen();
        break;
      case 5:
        child = const CompanyAccountsScreen();
        break;
      case 6:
        child = const FundTransfersScreen();
        break;
      case 7:
        child = const AdminExpensesScreen();
        break;
      case 8:
        child = const PlanningDesignScreen();
        break;
      case 9:
        child = const ReportsScreen();
        break;
      case 10:
        child = const SettingsScreen();
        break;
      default:
        child = AdminDashboardScreen(
          onNavigateToProjects: () => _onDestinationSelected(2),
          onNavigateToExpenses: () => _onDestinationSelected(7),
          onNavigateToTransfers: () => _onDestinationSelected(6),
        );
    }

    return AdminShell(
      selectedIndex: _currentIndex,
      onDestinationSelected: _onDestinationSelected,
      child: child,
    );
  }
}
