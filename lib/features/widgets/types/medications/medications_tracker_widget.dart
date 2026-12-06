import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/medications/medications_data.dart';

/// Medications and supplements tracker widget.
class MedicationsTrackerWidget extends WidgetDefinition<MedicationsData> {
  @override
  String get id => 'medications_tracker';

  @override
  String get name => 'Medikamente';

  @override
  String get description => 'Medikamente und Supplemente tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'medications': [
      {
        'name': 'Vitamin D',
        'dose': '1000 IE',
        'time': '08:00',
        'taken': true,
        'type': 'supplement',
      },
      {
        'name': 'Omega-3',
        'dose': '1 Kapsel',
        'time': '08:00',
        'taken': true,
        'type': 'supplement',
      },
      {
        'name': 'Aspirin',
        'dose': '100mg',
        'time': '20:00',
        'taken': false,
      },
    ],
    'upcoming': [
      {'name': 'Aspirin', 'time': 'in 2 Stunden'},
    ],
  };

  @override
  IconData get icon => Icons.medication;

  @override
  Color get color => Colors.blue;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  MedicationsData parseData(WidgetData? data) =>
      parseTyped(data, MedicationsData.fromJson, const MedicationsData());


  @override
  Widget buildView(
    BuildContext context,
    MedicationsData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final medications = data.medications;
    final upcoming = data.upcoming;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's schedule
          Text(l10n.medicationsToday, style: AppTheme.labelMedium),
          const SizedBox(height: 4),

          if (medications.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.medication, size: 48, color: context.colors.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text(
                    l10n.medicationsNoneToday,
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: medications.length,
              itemBuilder: (context, index) {
                final med = medications[index];
                final name = med.name ?? l10n.medicationName;
                final dose = med.dose;
                final time = med.time;
                final taken = med.taken;
                final type = med.type;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        taken ? Icons.check_circle : Icons.circle_outlined,
                        size: 16,
                        color: taken ? context.appColors.success : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: AppTheme.bodyMedium.copyWith(
                                decoration: taken
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            if (dose.isNotEmpty || time.isNotEmpty)
                              Text(
                                [
                                  dose,
                                  time,
                                ].where((s) => s.isNotEmpty).join(' · '),
                                style: AppTheme.labelSmall,
                              ),
                          ],
                        ),
                      ),
                      if (type == 'supplement')
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            l10n.supplementName,
                            style: AppTheme.labelSmall.copyWith(
                              color: context.appColors.success,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

          // Upcoming
          if (upcoming.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.medicationsNext, style: AppTheme.labelMedium),
            const SizedBox(height: 4),
            ...upcoming.map((u) {
              final name = u.name ?? l10n.medicationName;
              final time = u.time;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.alarm, size: 14, color: context.appColors.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('$name $time', style: AppTheme.bodySmall),
                    ),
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
