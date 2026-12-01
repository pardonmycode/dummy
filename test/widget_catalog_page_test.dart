import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/features/widgets/presentation/pages/widget_catalog_page.dart';
import 'package:widgetly/generated/app_localizations.dart';

import 'test_helpers.dart';

void main() {
  setUp(setupTestEnvironment);
  tearDown(teardownTestEnvironment);

  for (final name in ['Schritte', 'Wetter', 'Schlaf']) {
    testWidgets('preview of "$name" opens without an error', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              fl.GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en')],
            home: WidgetCatalogPage(),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), name);
      await tester.pump();
      final preview = find.byIcon(Icons.visibility).first;
      await tester.ensureVisible(preview);
      await tester.pump();
      await tester.tap(preview);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  }
}
