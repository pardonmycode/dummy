import 'package:go_router/go_router.dart';

import 'package:widgetly/features/dashboard/ui/views/dashboard_view.dart';
import 'package:widgetly/features/widgets/presentation/pages/widget_catalog_page.dart';
import 'package:widgetly/features/settings/presentation/pages/settings_page.dart';
import 'package:widgetly/features/auth/ui/login_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    // Simple auth check - in production this would check a stored token
    // For now, always allow access (no auth state management yet)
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
