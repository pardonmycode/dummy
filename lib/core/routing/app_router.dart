import 'package:go_router/go_router.dart';
import 'package:widgetly/core/services/auth_service.dart';
import 'package:widgetly/features/dashboard/ui/views/providers.dart';

import 'package:widgetly/features/dashboard/ui/views/dashboard_view.dart';
import 'package:widgetly/features/widgets/presentation/pages/widget_catalog_page.dart';
import 'package:widgetly/features/settings/presentation/pages/settings_page.dart';
import 'package:widgetly/features/auth/ui/login_page.dart';

/// Global auth service instance used for router redirects.
/// The router's redirect function is called before the ProviderScope is
/// available, so we use a singleton here. This is wired up in main.dart.
AuthService? globalAuthService;

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    // Only redirect when using API mode
    if (!kUseApi) return null;

    // Check if we're already on the login page
    final currentPath = state.matchedLocation;
    if (currentPath == '/login') return null;

    // Check if user is authenticated
    if (globalAuthService == null) {
      // No auth service configured, allow access
      return null;
    }

    final isAuth = await globalAuthService!.isAuthenticated();
    if (!isAuth) {
      // Redirect to login
      return '/login';
    }

    // If user is on login page but already authenticated, redirect to dashboard
    if (isAuth && currentPath == '/login') {
      return '/dashboard';
    }

    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/dashboard'),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      builder: (context, state) => const DashboardView(),
    ),
    GoRoute(
      path: '/widgets',
      name: 'widgets',
      builder: (context, state) => const WidgetCatalogPage(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);