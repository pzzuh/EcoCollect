import 'package:ecocollect/app/router/app_routes.dart';
import 'package:ecocollect/app/widgets/bottom_nav_shell.dart';
import 'package:ecocollect/features/auth/login_screen.dart';
import 'package:ecocollect/features/auth/register_screen.dart';
import 'package:ecocollect/features/home/home_screen.dart';
import 'package:ecocollect/features/profile/profile_screen.dart';
import 'package:ecocollect/features/report/report_screen.dart';
import 'package:ecocollect/features/report/report_success_screen.dart';
import 'package:ecocollect/features/rewards/rewards_screen.dart';
import 'package:ecocollect/features/schedule/schedule_screen.dart';
import 'package:ecocollect/features/segregation/segregation_screen.dart';
import 'package:ecocollect/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

CustomTransitionPage<T> _fadeSlide<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Cached router instance so it isn't recreated on every build.
GoRouter? _cachedRouter;

GoRouter buildRouter({Ref? ref}) {
  if (_cachedRouter != null) return _cachedRouter!;

  _cachedRouter = GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) {
      final authState = ref?.read(authProvider);
      final isAuthenticated = authState?.isAuthenticated ?? false;
      final isLoading = authState?.isLoading ?? true;

      // While auth state is loading, don't redirect.
      if (isLoading) return null;

      final isOnAuth = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // If not authenticated and not on an auth page, redirect to login.
      if (!isAuthenticated && !isOnAuth) {
        return AppRoutes.login;
      }

      // If authenticated and on an auth page, redirect to home.
      if (isAuthenticated && isOnAuth) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => BottomNavShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) =>
                _fadeSlide(key: state.pageKey, child: const HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.schedule,
            pageBuilder: (context, state) =>
                _fadeSlide(key: state.pageKey, child: const ScheduleScreen()),
          ),
          GoRoute(
            path: AppRoutes.report,
            pageBuilder: (context, state) =>
                _fadeSlide(key: state.pageKey, child: const ReportScreen()),
          ),
          GoRoute(
            path: AppRoutes.rewards,
            pageBuilder: (context, state) =>
                _fadeSlide(key: state.pageKey, child: const RewardsScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) =>
                _fadeSlide(key: state.pageKey, child: const ProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.segregation,
        pageBuilder: (context, state) => _fadeSlide(
          key: state.pageKey,
          child: const SegregationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.reportSuccess,
        pageBuilder: (context, state) => _fadeSlide(
          key: state.pageKey,
          child: const ReportSuccessScreen(),
        ),
      ),
    ],
  );

  return _cachedRouter!;
}
