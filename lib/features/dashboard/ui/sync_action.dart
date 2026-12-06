import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/dashboard_ui_state.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

/// Merges the dashboard with the backend and says how it went.
Future<void> syncDashboard(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final syncing = ref.read(isSyncingProvider.notifier)..setSyncing(true);
  try {
    final result = await ref.read(dashboardWidgetsProvider.notifier).sync();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.layoutSynced,
          Err(:final error) => l10n.syncFailed(error),
        }),
      ),
    );
  } finally {
    syncing.setSyncing(false);
  }
}
