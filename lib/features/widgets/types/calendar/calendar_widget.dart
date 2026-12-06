import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';

/// Calendar widget - shows upcoming events and next appointments.
class CalendarWidget extends WidgetDefinition<Map<String, dynamic>> {
  @override
  String get id => 'calendar';

  @override
  String get name => 'Kalender';

  @override
  String get description => 'Nächste Termine und Events';

  @override
  String get category => 'Produktivität';

  @override
  Map<String, dynamic> get sampleData => const {
    'today': 'Mittwoch, 25. November',
    'events': [
      {
        'title': 'Team Meeting',
        'start': '09:00',
        'end': '10:00',
        'location': 'Konferenzraum',
      },
      {
        'title': 'Mittagessen mit Kunden',
        'start': '12:30',
        'end': '13:30',
      },
      {'title': 'Projekt Review', 'start': '15:00', 'end': '16:00'},
    ],
    'freeSlots': [
      {'start': '10:00', 'end': '12:30'},
      {'start': '16:30', 'end': '18:00'},
    ],
  };

  @override
  IconData get icon => Icons.calendar_today;

  @override
  Color get color => AppTheme.primary;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  Set<WidgetSize> get supportedSizes => {WidgetSize.medium, WidgetSize.large};

  @override
  @override
  Map<String, dynamic> parseData(WidgetData? data) {
    if (data == null) {
      return {};
    }
    return data.data;
  }


  @override
  Widget buildView(
    BuildContext context,
    Map<String, dynamic> data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final today = data['today'] as String? ?? '';
    final events = data['events'] as List<dynamic>? ?? [];
    final freeSlots = data['freeSlots'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today header
          Text(today, style: AppTheme.titleMedium),
          const SizedBox(height: 8),

          // Events
          if (events.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.event, size: 48, color: context.colors.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text(l10n.calendarNoEvents, style: AppTheme.bodySmall),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final title = event['title']?.toString() ?? l10n.calendarEvent;
                final startTime = event['start']?.toString() ?? '';
                final endTime = event['end']?.toString() ?? '';
                final location = event['location']?.toString() ?? '';
                final isAllDay = event['allDay'] == true;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.event, size: 16, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: AppTheme.bodyMedium),
                            Text(
                              isAllDay ? l10n.calendarAllday : '$startTime - $endTime',
                              style: AppTheme.bodySmall,
                            ),
                            if (location.isNotEmpty)
                              Text(location, style: AppTheme.labelSmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          // Free slots
          if (freeSlots.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.calendarFreeSlots, style: AppTheme.labelMedium),
            const SizedBox(height: 4),
            ...freeSlots.map((slot) {
              final start = slot['start']?.toString() ?? '';
              final end = slot['end']?.toString() ?? '';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: context.appColors.success),
                    const SizedBox(width: 8),
                    Text('$start - $end', style: AppTheme.bodySmall),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
