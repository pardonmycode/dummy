
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_localizations;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/core/routing/app_router.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/ui/views/widget_providers.dart'
    show widgetDataProvider;
import 'package:widgetly/features/dashboard/ui/views/providers.dart'
    show dashboardWidgetsProvider;
import 'package:widgetly/core/services/auth_service.dart';

void main() {
  // Wire up global auth service for router redirects
  globalAuthService = AuthService();

  // Global Flutter error handler (widget build errors)
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exception}');
    debugPrint(details.stack.toString());
  };

  // Global Dart uncaught exception handler
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught exception: $error');
    debugPrint(stack.toString());
    return kReleaseMode;
  };

  runApp(const ProviderScope(child: WidgetlyApp()));
}

class WidgetlyApp extends ConsumerStatefulWidget {
  const WidgetlyApp({super.key});

  @override
  ConsumerState<WidgetlyApp> createState() => _WidgetlyAppState();
}

class _WidgetlyAppState extends ConsumerState<WidgetlyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh all widgets when app resumes
      final dashboardState = ref.read(dashboardWidgetsProvider);
      final widgets = dashboardState.value?.widgets ?? [];
      for (final w in widgets) {
        ref.invalidate(widgetDataProvider(w.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Widgetly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      supportedLocales: const [
        Locale('en'),
        Locale('de'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (Locale? locale, Iterable<Locale> supported) {
        final localeCode = locale?.languageCode;
        if (localeCode != null) {
          for (final supportedLocale in supported) {
            if (supportedLocale.languageCode == localeCode) {
              return supportedLocale;
            }
          }
        }
        return supported.first;
      },
      routerConfig: appRouter,
    );
  }
}