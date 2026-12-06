import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/mood/mood_data.dart';

/// Mood tracker widget - shows current mood and weekly trend.
class MoodTrackerWidget extends WidgetDefinition<MoodData> {
  @override
  String get id => 'mood_tracker';

  @override
  String get name => 'Stimmung';

  @override
  String get description => 'Tägliche Stimmung tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'mood': 4,
    'note': 'Fühle mich gut nach dem Training',
    'week': [3, 4, 5, 4, 3, 4, 4],
  };

  @override
  IconData get icon => Icons.sentiment_satisfied;

  @override
  Color get color => AppTheme.accent;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  MoodData parseData(WidgetData? data) =>
      parseTyped(data, MoodData.fromJson, const MoodData());


  @override
  Widget buildView(
    BuildContext context,
    MoodData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final mood = data.mood.clamp(1, 5);
    final note = data.note;
    final week = data.week;

    final moodIcons = [
      Icons.sentiment_very_dissatisfied,
      Icons.sentiment_dissatisfied,
      Icons.sentiment_neutral,
      Icons.sentiment_satisfied,
      Icons.sentiment_very_satisfied,
    ];

    final moodColors = [
      Colors.red,
      Colors.orange,
      Colors.amber,
      Colors.green,
      Colors.deepPurple,
    ];

    final moodLabels = [
      l10n.moodVeryBad,
      l10n.moodBad,
      l10n.moodNeutral,
      l10n.moodGood,
      l10n.moodVeryGood,
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's mood
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: moodColors[mood - 1].withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              children: [
                Icon(
                  moodIcons[mood - 1],
                  size: 24,
                  color: moodColors[mood - 1],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.moodToday, style: AppTheme.labelSmall),
                      Text(moodLabels[mood - 1], style: AppTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(note, style: AppTheme.bodySmall),
          ],

          // Weekly trend
          if (week.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: week.map((dayMood) {
                final dayMoodInt = dayMood.clamp(1, 5);
                return Icon(
                  moodIcons[dayMoodInt - 1],
                  size: 16,
                  color: moodColors[dayMoodInt - 1],
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
