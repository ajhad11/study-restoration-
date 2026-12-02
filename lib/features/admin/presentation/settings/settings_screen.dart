import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/config/supabase_config.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _repo = BuildTrackRepository();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final currentUser = authState is Authenticated ? authState.user : null;
    final categories = _repo.getConstructionCategories();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'System Settings & Preferences',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.mainText),
          ),
          const SizedBox(height: 4),
          const Text(
            'Configure company profile, branding, currency conventions, categories, and database connections.',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 24),

          // Company Profile Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/Logo (2).png',
                      width: 72,
                      height: 72,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.primaryNavy,
                        child: const Icon(Icons.business, color: Colors.white, size: 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BuildTrack',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage Projects. Track Every Rupee.',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primaryBlue),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Professional construction enterprise project management and financial control platform for Indian contracting and residential building companies.',
                          style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Currency & Financial Accounting Settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Financial & Currency Conventions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.currency_rupee, color: AppColors.primaryBlue),
                    title: const Text('Primary Currency Symbol', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Default currency for all contracts, payments, site expenses, and statements'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(6)),
                      child: const Text('INR (₹)', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.percent, color: AppColors.growthGreen),
                    title: const Text('Standard Construction Target Profit Margin', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Company policy targets 15% of agreed construction cost ONLY'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(6)),
                      child: const Text('15.00 %', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.growthGreen)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Supabase Connection Status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Supabase Cloud Backend Connection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        SupabaseConfig.isConfigured ? Icons.check_circle : Icons.offline_bolt,
                        color: SupabaseConfig.isConfigured ? AppColors.growthGreen : AppColors.warningOrange,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        SupabaseConfig.isConfigured
                            ? 'Connected to Live Cloud Supabase Database (${SupabaseConfig.url})'
                            : 'Local Hybrid Mode Active (Pass SUPABASE_URL and SUPABASE_ANON_KEY to link live database)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: SupabaseConfig.isConfigured ? AppColors.growthGreen : AppColors.warningOrange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Active Categories
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active Administrator Session', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryNavy,
                      child: Text(
                        (currentUser?.fullName.isNotEmpty ?? false) ? currentUser!.fullName[0] : 'A',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(currentUser?.fullName ?? 'Administrator', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${currentUser?.email ?? "admin@buildtrack.in"} • ${currentUser?.role.toUpperCase() ?? "ADMIN"}'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Active Categories
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Configured Construction Categories', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) => Chip(
                      label: Text(cat, style: const TextStyle(fontSize: 12)),
                      backgroundColor: AppColors.background,
                    )).toList(),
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
