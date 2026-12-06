import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:widgetly/core/models/tracker_base.dart';
import 'package:widgetly/features/widgets/types/weather/weather_data.dart';
import 'package:widgetly/features/widgets/types/steps/steps_data.dart';
import 'package:widgetly/features/widgets/types/parties/party_event.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/types/mood/mood_data.dart';
import 'package:widgetly/features/widgets/types/stress/stress_data.dart';
import 'package:widgetly/features/widgets/types/tasks/tasks_data.dart';

void main() {
  group('Typed data models - JSON roundtrip', () {
    test('WeatherData roundtrip via jsonEncode/Decode', () {
      const data = WeatherData(
        temperature: 25.5,
        condition: 'sunny',
        icon: '☀️',
        hourly: [
          HourlyForecast(time: '14:00', temp: 26.0, icon: '☀️'),
          HourlyForecast(time: '15:00', temp: 25.0, icon: '⛅'),
        ],
        daily: [
          DailyForecast(date: '2026-11-28', high: 28.0, low: 18.0, icon: '☀️'),
        ],
      );

      // Encode to JSON string, then decode back to Map
      final jsonStr = jsonEncode(data.toJson());
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final restored = WeatherData.fromJson(json);

      expect(restored.temperature, 25.5);
      expect(restored.condition, 'sunny');
      expect(restored.hourly.length, 2);
      expect(restored.hourly[0].time, '14:00');
      expect(restored.daily.length, 1);
    });

    test('StepsData roundtrip via jsonEncode/Decode', () {
      const data = StepsData(
        steps: 8500,
        goal: 10000,
        distanceKm: 6.46,
        calories: 387,
        streak: 3,
      );

      final jsonStr = jsonEncode(data.toJson());
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final restored = StepsData.fromJson(json);

      expect(restored.steps, 8500);
      expect(restored.goal, 10000);
      expect(restored.distanceKm, 6.46);
      expect(restored.streak, 3);
    });

    test('PartiesData roundtrip via jsonEncode/Decode', () {
      const data = PartiesData(
        events: [
          PartyEvent(
            name: 'Club Night',
            venue: 'Kraftwerk',
            time: '22:00',
            lat: 52.51,
            lng: 13.39,
            genre: 'club',
          ),
        ],
      );

      final jsonStr = jsonEncode(data.toJson());
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final restored = PartiesData.fromJson(json);

      expect(restored.events.length, 1);
      expect(restored.events[0].name, 'Club Night');
      expect(restored.events[0].lat, 52.51);
      expect(restored.events[0].genre, 'club');
    });

    test('TrackerBase methods via extension', () {
      const tracker = TrackerBase(target: 10000, unit: 'steps');

      // addEntry returns new instance (immutability)
      final tracker2 = tracker.addEntry(500);
      expect(tracker2.entries.length, 1);
      expect(tracker.entries.length, 0); // original unchanged

      // calculateProgress works
      final progress = tracker2.calculateProgress();
      expect(progress, greaterThan(0.0));

      // getPeriodTotal works
      final total = tracker2.getPeriodTotal();
      expect(total, 500);

      // JSON serialization
      final json = tracker2.toJson();
      expect(json['target'], 10000);
      expect((json['entries'] as List).length, 1);
    });
  });

  group('Typed data of every widget (3.2)', () {
    final definitions =
        ProviderContainer().read(widgetRegistryProvider).getAll();

    /// Runs [body] and returns what it printed with debugPrint.
    List<String> printed(void Function() body) {
      final lines = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => lines.add('$message');
      try {
        body();
      } finally {
        debugPrint = original;
      }
      return lines;
    }

    test('no widget reads its data as a plain map any more', () {
      final untyped = [
        for (final file in Directory('lib/features/widgets/types')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')))
          if (file
              .readAsStringSync()
              .contains('WidgetDefinition<Map<String, dynamic>>'))
            file.path,
      ];
      expect(untyped, isEmpty);
    });

    for (final definition in definitions) {
      test('${definition.id} reads its sample data without falling back', () {
        final lines = printed(() => definition.parseData(
              WidgetData(data: definition.sampleData, generatedAt: DateTime(2026)),
            ));
        expect(lines.where((l) => l.contains('Unreadable data')), isEmpty);
      });
    }

    test('malformed data shows the empty widget instead of an error', () {
      final stress = definitions.firstWhere((d) => d.id == 'stress_tracker');
      late Object? parsed;
      final lines = printed(() {
        parsed = stress.parseData(
          WidgetData(data: const {'level': 'hoch'}, generatedAt: DateTime(2026)),
        );
      });
      expect(parsed, const StressData());
      expect(lines.single, contains('Unreadable data'));
    });

    test('missing fields get their defaults, list items are typed', () {
      final tasks = TasksData.fromJson({
        'tasks': [
          {'title': 'A', 'completed': true},
          {'time': '10:00'},
        ],
      });
      expect(tasks.completed, 0);
      expect(tasks.tasks.first.completed, isTrue);
      expect(tasks.tasks.last.title, isNull);
      expect(tasks.tasks.last.priority, 'normal');
      expect(const MoodData().week, isEmpty);
    });
  });
}

