import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';

class AdminShell extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;

  const AdminShell({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.child,
  });

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _isSidebarCollapsed = false;

  final List<_NavEntry> _navItems = const [
    _NavEntry(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
    _NavEntry(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Clients'),
    _NavEntry(icon: Icons.apartment_outlined, activeIcon: Icons.apartment, label: 'Projects'),
    _NavEntry(icon: Icons.badge_outlined, activeIcon: Icons.badge, label: 'Supervisors'),
    _NavEntry(icon: Icons.payments_outlined, activeIcon: Icons.payments, label: 'Client Payments'),
    _NavEntry(icon: Icons.account_balance_outlined, activeIcon: Icons.account_balance, label: 'Company Accounts'),
    _NavEntry(icon: Icons.send_time_extension_outlined, activeIcon: Icons.send_time_extension, label: 'Fund Transfers'),
    _NavEntry(icon: Icons.shopping_cart_outlined, activeIcon: Icons.shopping_cart, label: 'Expenses & Purchases'),
    _NavEntry(icon: Icons.architecture_outlined, activeIcon: Icons.architecture, label: 'Planning & Designing'),
    _NavEntry(icon: Icons.summarize_outlined, activeIcon: Icons.summarize, label: 'Reports'),
    _NavEntry(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final userName = authState is Authenticated ? authState.user.fullName : 'Administrator';
    final userRole = authState is Authenticated ? authState.user.role.toUpperCase() : 'ADMIN';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Collapsible Left Desktop Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _isSidebarCollapsed ? 76 : 256,
            decoration: const BoxDecoration(
              color: AppColors.darkSidebar,
              border: Border(
                right: BorderSide(color: Color(0xFF1E293B), width: 1),
              ),
            ),
            child: Column(
              children: [
                // Brand Header with BuildTrack Logo
                Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/Logo (2).png',
                          width: 36,
                          height: 36,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Container(
                            width: 36,
                            height: 36,
                            color: AppColors.primaryBlue,
                            child: const Icon(Icons.business, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                      if (!_isSidebarCollapsed) ...[
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BuildTrack',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              Text(
                                'Admin Portal',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(color: Color(0xFF1E293B), height: 1),

                // Navigation Items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    itemCount: _navItems.length,
                    itemBuilder: (context, index) {
                      final item = _navItems[index];
                      final isSelected = widget.selectedIndex == index;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: InkWell(
                          onTap: () => widget.onDestinationSelected(index),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                                  size: 20,
                                ),
                                if (!_isSidebarCollapsed) ...[
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                                        fontSize: 13,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Collapse Toggle
                const Divider(color: Color(0xFF1E293B), height: 1),
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: _isSidebarCollapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
                    children: [
                      if (!_isSidebarCollapsed)
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text(
                            'Collapse menu',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          ),
                        ),
                      IconButton(
                        icon: Icon(
                          _isSidebarCollapsed ? Icons.chevron_right : Icons.chevron_left,
                          color: const Color(0xFF94A3B8),
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _isSidebarCollapsed = !_isSidebarCollapsed;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main View with Top Bar
          Expanded(
            child: Column(
              children: [
                // Desktop Top Header
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _navItems[widget.selectedIndex].label,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mainText,
                        ),
                      ),
                      const Spacer(),

                      // Tagline & Currency Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'Currency: ',
                              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                            ),
                            Text(
                              'INR (₹)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),

                      // User Profile Menu
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: AppColors.primaryNavy,
                              child: Text(
                                userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  userName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mainText,
                                  ),
                                ),
                                Text(
                                  userRole,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.secondaryText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.logout, size: 16, color: AppColors.secondaryText),
                              tooltip: 'Sign Out',
                              onPressed: () {
                                context.read<AuthCubit>().signOut();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Active Module Content Area
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavEntry {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavEntry({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
