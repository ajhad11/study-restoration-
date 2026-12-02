import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'dashboard/supervisor_dashboard_screen.dart';
import 'projects/assigned_projects_screen.dart';
import 'expenses/add_expense_screen.dart';
import 'expenses/expense_history_screen.dart';
import 'funds/fund_history_screen.dart';
import 'profile/supervisor_profile_screen.dart';

class SupervisorShell extends StatefulWidget {
  const SupervisorShell({super.key});

  @override
  State<SupervisorShell> createState() => _SupervisorShellState();
}

class _SupervisorShellState extends State<SupervisorShell> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      SupervisorDashboardScreen(
        onAddExpenseTap: () => _navigateToTab(2),
        onViewProjectsTap: () => _navigateToTab(1),
        onViewHistoryTap: () => _navigateToTab(3),
        onViewFundsTap: () => _navigateToTab(4),
      ),
      const AssignedProjectsScreen(),
      AddExpenseScreen(
        onExpenseAdded: () => _navigateToTab(3),
      ),
      const ExpenseHistoryScreen(),
      const FundHistoryScreen(),
      const SupervisorProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        backgroundColor: Colors.white,
        elevation: 4,
        indicatorColor: AppColors.primaryBlue.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.primaryBlue),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.apartment_outlined),
            selectedIcon: Icon(Icons.apartment, color: AppColors.primaryBlue),
            label: 'Sites',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle, color: AppColors.primaryBlue),
            label: 'Add Expense',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: AppColors.primaryBlue),
            label: 'Purchases',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet, color: AppColors.primaryBlue),
            label: 'Passbook',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primaryBlue),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
