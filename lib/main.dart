import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/buildtrack_repository.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'services/supabase_debug_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase if keys provided
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
      if (kDebugMode) {
        await SupabaseDebugService.dumpAllTables();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Supabase initialization note: $e');
      }
    }
  } else {
    // Also check SupabaseConfig default
    await SupabaseConfig.initialize();
  }

  final repository = BuildTrackRepository();
  final authCubit = AuthCubit(repository);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BuildTrackRepository>.value(value: repository),
      ],
      child: BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: BuildTrackApp(authCubit: authCubit),
      ),
    ),
  );
}

class BuildTrackApp extends StatefulWidget {
  final AuthCubit authCubit;

  const BuildTrackApp({super.key, required this.authCubit});

  @override
  State<BuildTrackApp> createState() => _BuildTrackAppState();
}

class _BuildTrackAppState extends State<BuildTrackApp> {
  late final _router = AppRouter.createRouter(widget.authCubit);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: widget.authCubit,
      child: MaterialApp.router(
        title: 'BuildTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
