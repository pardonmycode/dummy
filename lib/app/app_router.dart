import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:widgetly/core/config/app_config.dart';
import 'package:widgetly/core/services/auth_service.dart';

import 'package:widgetly/features/dashboard/ui/dashboard_view.dart';
import 'package:widgetly/features/dashboard/ui/widget_catalog_page.dart';
import 'package:widgetly/features/dashboard/ui/widget_detail_page.dart';
import 'package:widgetly/features/settings/ui/settings_page.dart';
import 'package:widgetly/features/auth/ui/login_page.dart';

/// App router. With the real backend, pages other than /login need a login.
/// AuthService triggers the redirect again after every login and logout.
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authServiceProvider);
  final useApi = ref.watch(appConfigProvider).useApi;
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) async {
      if (!useApi) return null;

      final onLoginPage = state.matchedLocation == '/login';
      final isAuthenticated = await auth.isAuthenticated();
      if (!isAuthenticated) return onLoginPage ? null : '/login';
      return onLoginPage ? '/dashboard' : null;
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
        path: '/widget/:id',
        name: 'widget',
        builder: (context, state) =>
            WidgetDetailPage(instanceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
