import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/widget_data_providers.dart'
    show widgetDataProvider;
import 'package:widgetly/features/dashboard/ui/widget_card_builder.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/widgets/ui/card/widget_card.dart'
    show WidgetStateView;
import 'package:widgetly/generated/app_localizations_extension.dart';

/// One widget on its own page: full width, the full system text size (a
/// tile stops at [WidgetCard.maxTextScale]), every source, and refresh and
/// configure. It shows the same view as the tile and shares its data.
class WidgetDetailPage extends ConsumerWidget {
  const WidgetDetailPage({super.key, required this.instanceId});

  final String instanceId;

  /// Height of the widget view at text size 100 %. It grows with the text,
  /// and the page scrolls, so large text is not cut off.
  static const viewHeight = 360.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final instance = ref.watch(
      dashboardWidgetsProvider.select(
        (state) =>
            state.value?.widgets.where((w) => w.id == instanceId).firstOrNull,
      ),
    );
    final definition = instance == null
        ? null
        : ref.watch(widgetRegistryProvider).get(instance.widgetType);
    if (instance == null || definition == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.widgetGone)),
      );
    }

    final shown = watchShownData(ref, instance.id);
    final data = shown.data;
    return Scaffold(
      appBar: AppBar(
        title: Text(definition.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () => ref.invalidate(widgetDataProvider(instance.id)),
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: l10n.configure,
            onPressed: () =>
                configureWidget(context, ref, instance, definition),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final height = math.max(
              constraints.maxHeight * 0.6,
              viewHeight * math.max(1, textScale),
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (shown.state == WidgetDataState.offline)
                    _Notice(icon: Icons.cloud_off, text: l10n.offlineCached),
                  SizedBox(
                    height: height,
                    child: WidgetStateView(
                      definition: definition,
                      data: data,
                      state: shown.state,
                      config: WidgetConfig(instance.config),
                      onQuickAdd: shown.state == WidgetDataState.ready
                          ? quickAddFor(context, ref, instance)
                          : null,
                    ),
                  ),
                  if (data != null) ..._details(context, data),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _details(BuildContext context, WidgetData data) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final generated = data.generatedAt.toLocal();
    final subtle = Theme.of(context).colorScheme.onSurfaceVariant;
    return [
      const SizedBox(height: AppTheme.spacingMd),
      Text(
        l10n.widgetUpdated(
          '${localizations.formatShortDate(generated)} '
          '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(generated))}',
        ),
        style: AppTheme.bodySmall.copyWith(color: subtle),
      ),
      if (data.sources.isNotEmpty) ...[
        const SizedBox(height: AppTheme.spacingMd),
        Text(l10n.sources, style: AppTheme.labelMedium),
        const SizedBox(height: AppTheme.spacingXs),
        for (final source in data.sources)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spacingXs),
            child: SelectableText(
              [
                if (source['name'] != null) '${source['name']}',
                if (source['url'] != null) '${source['url']}',
              ].join(' – '),
              style: AppTheme.bodySmall,
            ),
          ),
      ],
    ];
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.warning;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppTheme.spacingXs),
          Expanded(child: Text(text, style: AppTheme.bodySmall)),
        ],
      ),
    );
  }
}
