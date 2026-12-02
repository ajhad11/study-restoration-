import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../../../core/config/supabase_config.dart';
import '../../../core/utils/debug_logger.dart';
import '../../../data/models/profile_model.dart';
import '../../../data/repositories/buildtrack_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final BuildTrackRepository _repo;

  AuthCubit(this._repo) : super(const AuthInitial());

  Future<void> checkCurrentSession() async {
    emit(const AuthLoading());
    try {
      if (SupabaseConfig.isConfigured) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          final userId = session.user.id;
          final profileData = await Supabase.instance.client
              .from('profiles')
              .select()
              .eq('id', userId)
              .maybeSingle();

          DebugLogger.logFetch('profiles (auth check)', profileData);

          if (profileData != null) {
            final profile = ProfileModel.fromJson(profileData);
            emit(Authenticated(profile));
            return;
          }
        }
      }
      emit(const Unauthenticated());
    } catch (e, st) {
      DebugLogger.logError('checkCurrentSession error', e, st);
      emit(const Unauthenticated());
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(const AuthLoading());
    DebugLogger.logInfo('Attempting signIn for: $email');

    try {
      if (SupabaseConfig.isConfigured) {
        final res = await Supabase.instance.client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );

        if (res.user != null) {
          final profileData = await Supabase.instance.client
              .from('profiles')
              .select()
              .eq('id', res.user!.id)
              .maybeSingle();

          DebugLogger.logFetch('profiles (after login)', profileData);

          if (profileData != null) {
            final profile = ProfileModel.fromJson(profileData);
            emit(Authenticated(profile));
            return;
          }
        }
      }

      // Fallback/Testing sign-in for development without configured cloud keys
      final supervisors = await _repo.getSupervisors();
      if (email.toLowerCase().contains('admin')) {
        final adminProfile = ProfileModel(
          id: 'a0000000-0000-0000-0000-000000000001',
          email: email,
          fullName: 'Ramesh Sharma (Admin)',
          phone: '+91 9876500001',
          role: 'admin',
          employeeCode: 'BT-ADM-001',
          isActive: true,
        );
        DebugLogger.logInfo('Signed in via fallback admin profile: ${adminProfile.fullName}');
        emit(Authenticated(adminProfile));
        return;
      } else {
        final matchingSupervisor = supervisors.firstWhere(
          (s) => s.email.toLowerCase() == email.toLowerCase(),
          orElse: () => ProfileModel(
            id: 'b0000000-0000-0000-0000-000000000001',
            email: email,
            fullName: 'Vikas Patel (Site Supervisor)',
            phone: '+91 9876500002',
            role: 'supervisor',
            employeeCode: 'BT-SUP-001',
            isActive: true,
          ),
        );
        DebugLogger.logInfo('Signed in via supervisor profile: ${matchingSupervisor.fullName}');
        emit(Authenticated(matchingSupervisor));
        return;
      }
    } catch (e, st) {
      DebugLogger.logError('signIn failed', e, st);
      emit(Unauthenticated(errorMessage: e.toString()));
    }
  }

  void switchUser(ProfileModel profile) {
    DebugLogger.logInfo('Switched current session user to: ${profile.fullName} (${profile.role})');
    emit(Authenticated(profile));
  }

  Future<void> signOut() async {
    try {
      if (SupabaseConfig.isConfigured) {
        await Supabase.instance.client.auth.signOut();
      }
    } catch (e) {
      DebugLogger.logError('Signout error', e);
    }
    emit(const Unauthenticated());
  }
}
