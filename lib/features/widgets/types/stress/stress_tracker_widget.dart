import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';

/// Stress tracker widget - shows stress level and trend.
class StressTrackerWidget extends WidgetDefinition<Map<String, dynamic>> {
  @override
  String get id => 'stress_tracker';

  @override
  String get name => 'Stress';

  @override
  String get description => 'Täglichen Stresslevel tracken';

  @override
  String get category => 'Gesundheit';

  @override
  Map<String, dynamic> get sampleData => const {
    'level': 45,
    'trend': 'down',
    'advice': 'Tiefenatmung kann helfen, den Stress zu reduzieren.',
  };

  @override
  IconData get icon => Icons.heart_broken;

  @override
  Color get color => Colors.orange;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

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
    final level = (data['level'] as num?)?.toInt() ?? 50;
    final advice = data['advice'] as String? ?? '';

    final levelColor = level < 30
        ? context.appColors.success
        : level < 70
        ? context.appColors.warning
        : context.colors.error;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.stressToday, style: AppTheme.titleMedium),
              Text(
                '$level%',
                style: AppTheme.titleMedium.copyWith(color: levelColor),
              ),
            ],
          ),
          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: level / 100.0,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(levelColor),
          ),
          const SizedBox(height: 4),

          Text(
            level < 30
                ? l10n.stressLow
                : level < 70
                ? l10n.stressModerate
                : l10n.stressHigh,
            style: AppTheme.bodySmall,
          ),
          const SizedBox(height: 8),

          if (advice.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(child: Text(advice, style: AppTheme.bodySmall)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
