
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_localizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/routing/app_router.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/framework/widget_schema_migration.dart';
import 'package:widgetly/features/widgets/framework/widget_background_refresh.dart';

void main() {
  registerDefaultMigrations();
  runApp(const ProviderScope(child: WidgetlyApp()));
}

class WidgetlyApp extends StatefulWidget {
  const WidgetlyApp({super.key});

  @override
  State<WidgetlyApp> createState() => _WidgetlyAppState();
}

class _WidgetlyAppState extends State<WidgetlyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widgetBackgroundRefresh.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widgetBackgroundRefresh.refreshAllOnResume();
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
