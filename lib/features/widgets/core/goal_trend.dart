import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/theme/theme.dart';

/// Goal progress and trend, shared by the body trackers (weight, body fat,
/// resting heart rate), so they cannot drift apart again (R2-M9).

/// How far [current] has come from [start] towards [goal], from 0 to 1.
///
/// Works for goals below the start (losing weight) and above it (gaining):
/// moving away from the goal is 0, reaching or passing it is 1.
double goalProgress({
  required double start,
  required double current,
  required double goal,
}) {
  final distance = start - goal;
  if (distance == 0) return current == goal ? 1 : 0;
  return ((start - current) / distance).clamp(0.0, 1.0).toDouble();
}

/// True once [current] has reached [goal] coming from [start].
bool goalReached({
  required double start,
  required double current,
  required double goal,
}) => goalProgress(start: start, current: current, goal: goal) >= 1;

enum Trend {
  falling,
  rising,
  stable;

  /// The trend as the data sends it: "down", "up", anything else is stable.
  static Trend parse(String? value) => switch (value) {
    'down' => Trend.falling,
    'up' => Trend.rising,
    _ => Trend.stable,
  };
}

/// The trend of a value with a short text.
///
/// The colors mean the same everywhere: green when the value moves towards
/// the goal, amber when it moves away, grey when it stays the same.
/// [fallingIsGood] says which direction is towards the goal.
class TrendBanner extends StatelessWidget {
  const TrendBanner({
    super.key,
    required this.trend,
    required this.text,
    this.detail,
    this.fallingIsGood = true,
  });

  final Trend trend;
  final String text;
  final String? detail;
  final bool fallingIsGood;

  Color color(BuildContext context) {
    if (trend == Trend.stable) return context.colors.onSurfaceVariant;
    final good = (trend == Trend.falling) == fallingIsGood;
    return good ? context.appColors.success : context.appColors.warning;
  }

  IconData get icon => switch (trend) {
    Trend.falling => Icons.trending_down,
    Trend.rising => Icons.trending_up,
    Trend.stable => Icons.remove,
  };

  @override
  Widget build(BuildContext context) {
    final color = this.color(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: AppTheme.bodyMedium),
                if (detail != null && detail!.isNotEmpty)
                  Text(detail!, style: AppTheme.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
