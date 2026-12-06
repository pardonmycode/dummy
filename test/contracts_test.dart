import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/types/parties/parties_widget.dart';
import 'package:widgetly/features/widgets/types/parties/tile_provider.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart';
import 'package:widgetly/generated/app_localizations.dart';

/// App and backend agree on the data of AI widgets (R2-H1).
///
/// `contracts/widget_data/<widget>.json` is an answer as the backend sends
/// it; backend/tests/test_contracts.py checks it against the backend. The
/// party widget once read other field names and stayed empty with real data.
Map<String, dynamic> _example(String name) =>
    jsonDecode(File('contracts/widget_data/$name.json').readAsStringSync())
        as Map<String, dynamic>;

class _BlankTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}

void main() {
  group('parties', () {
    final answer = _example('parties');
    final data = WidgetData.fromJson(answer);
    final events = PartiesWidget().parseData(data).events;
    final sent = (answer['data'] as Map)['events'] as List;

    test('every event the backend sends is shown', () {
      expect(events, hasLength(sent.length));
      for (final (index, event) in events.indexed) {
        final raw = sent[index] as Map;
        expect(event.name, raw['name']);
        expect(event.venue, raw['location']);
        expect(event.time, matches(RegExp(r'^\d\d:\d\d$')));
        expect(event.time, (raw['start'] as String).substring(11, 16));
        expect(event.lat, (raw['coordinates'] as Map)['lat']);
        expect(event.lng, (raw['coordinates'] as Map)['lon']);
        expect(event.link, raw['link']);
      }
    });

    test('the sources reach the tile', () {
      expect(data.sources, isNotEmpty);
      expect(data.sources.first['name'], isNotEmpty);
    });

    test('events without coordinates are listed, not dropped', () {
      final withoutMap = PartiesWidget().parseData(
        WidgetData(
          data: {
            'events': [
              {
                'name': 'Ohne Ort',
                'location': 'Irgendwo',
                'start': '2026-12-06T23:30:00',
              },
            ],
          },
          generatedAt: DateTime(2026),
        ),
      );
      expect(withoutMap.events.single.time, '23:30');
      expect(withoutMap.events.single.lat, isNull);
    });

    testWidgets('the tile shows the events and the source', (tester) async {
      final definition = PartiesWidget();
      const instance = WidgetInstance(
        widgetType: 'parties',
        size: WidgetSize.large,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tileProviderProvider.overrideWith((ref) => _BlankTiles()),
          ],
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              fl.GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('de')],
            locale: const Locale('de'),
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 600,
                child: WidgetCard(
                  definition: definition,
                  instance: instance,
                  data: data,
                  state: WidgetDataState.ready,
                  config: WidgetConfig(instance.config),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final l10n = await AppLocalizations.delegate.load(const Locale('de'));
      expect(find.text(l10n.partiesNoEvents), findsNothing);
      expect(find.text((sent.first as Map)['name'] as String), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(
        find.text(l10n.source(data.sources.first['name'] as String)),
        findsOneWidget,
      );
    });
  });
}
