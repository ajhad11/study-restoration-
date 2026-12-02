import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/cubit/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/admin/presentation/admin_main_screen.dart';
import '../../features/supervisor/presentation/supervisor_shell.dart';
import '../../screens/splash_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  static GoRouter createRouter(AuthCubit authCubit) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(authCubit.stream),
      redirect: (context, state) {
        final authState = authCubit.state;
        final isLoggingIn = state.matchedLocation == '/login';
        final isSplashing = state.matchedLocation == '/splash';

        if (authState is AuthInitial || authState is AuthLoading) {
          return null; // stay on splash or current route while loading
        }

        if (authState is Unauthenticated) {
          return isLoggingIn ? null : '/login';
        }

        if (authState is Authenticated) {
          final role = authState.user.role;
          if (isLoggingIn || isSplashing) {
            return role == 'admin' ? '/admin' : '/supervisor';
          }
          // Prevent supervisors from accessing admin routes
          if (role == 'supervisor' && state.matchedLocation.startsWith('/admin')) {
            return '/supervisor';
          }
          // Prevent admins from accessing supervisor routes
          if (role == 'admin' && state.matchedLocation.startsWith('/supervisor')) {
            return '/admin';
          }
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/admin',
          name: 'admin',
          builder: (context, state) => const AdminMainScreen(),
        ),
        GoRoute(
          path: '/supervisor',
          name: 'supervisor',
          builder: (context, state) => const SupervisorShell(),
        ),
      ],
    );
  }
}
