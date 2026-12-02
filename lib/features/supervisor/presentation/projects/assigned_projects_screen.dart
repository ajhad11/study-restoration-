import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/repositories/buildtrack_repository.dart';

class AssignedProjectsScreen extends StatefulWidget {
  const AssignedProjectsScreen({super.key});

  @override
  State<AssignedProjectsScreen> createState() => _AssignedProjectsScreenState();
}

class _AssignedProjectsScreenState extends State<AssignedProjectsScreen> {
  final _repo = BuildTrackRepository();
  bool _isLoading = true;
  List<ProjectModel> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoading = true);
    final authState = context.read<AuthCubit>().state;
    String? supervisorId;
    if (authState is Authenticated) {
      supervisorId = authState.user.id;
    }

    final projects = await _repo.getProjects(supervisorId: supervisorId);
    if (mounted) {
      setState(() {
        _projects = projects;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Loading assigned sites...'),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Assigned Sites & Projects'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadProjects,
        child: _projects.isEmpty
            ? const EmptyState(
                title: 'No Projects Assigned',
                message: 'Your administrator will assign construction sites to your supervisor profile.',
                icon: Icons.apartment_outlined,
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _projects.length,
                itemBuilder: (context, index) {
                  final p = _projects[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText),
                                ),
                              ),
                              StatusBadge(status: p.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 16, color: AppColors.secondaryText),
                              const SizedBox(width: 6),
                              Text('Client: ${p.clientName ?? 'Dr. Rajan Nair'}', style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on_outlined, size: 16, color: AppColors.secondaryText),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  p.siteAddress ?? 'Address not specified',
                                  style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
                                ),
                              ),
                            ],
                          ),
                          if (p.notes != null && p.notes!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Scope: ${p.notes}',
                                style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
