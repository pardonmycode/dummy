import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/registry.dart';

void showWidgetCatalogSheet(BuildContext context, WidgetRef ref) {
  final registry = ref.read(widgetRegistryProvider);
  final widgets = registry.getAll();

  unawaited(showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    // There are more widgets than fit on a phone screen, so the list scrolls
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.l10n.addWidgets, style: AppTheme.titleMedium),
          const SizedBox(height: 16),
          for (final def in widgets)
            ListTile(
              leading: Icon(def.icon, color: def.color),
              title: Text(def.name),
              subtitle: Text(def.description),
              trailing: const Icon(Icons.add, color: AppTheme.primary),
              onTap: () {
                ref.read(dashboardWidgetsProvider.notifier).addWidget(def.id);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    ),
  ));
}
