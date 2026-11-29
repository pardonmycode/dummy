import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/domain/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/domain/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/ui/views/providers.dart'
    show
        dashboardWidgetsProvider,
        isSyncingProvider;
import 'package:widgetly/features/widgets/framework/widget_instance.dart';

void showSyncOptions(
  BuildContext context,
  WidgetRef ref,
) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.sync, style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.cloud_upload),
              title: Text(context.l10n.uploadToServer),
              subtitle: Text(context.l10n.uploadDescription),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(ctx);
                ref.read(isSyncingProvider.notifier).update((s) => true);
                try {
                  final syncService = DashboardSyncService();
                  final widgets = ref.read(dashboardWidgetsProvider);
                  final activeDashboard = ref.read(dashboardNotifierProvider.notifier).activeDashboard;
                  if (activeDashboard != null) {
                    final syncResult = await syncService.syncToServer([
                      {
                        'id': activeDashboard.id,
                        'name': activeDashboard.name,
                        'widgets': widgets.map((w) => w.toJson()).toList(),
                      },
                    ]);

                    switch (syncResult) {
                      case Ok():
                        messenger.showSnackBar(
                          SnackBar(content: Text(context.l10n.layoutSynced)),
                        );
                        break;
                      case Err(error: final e):
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(e ?? context.l10n.syncFailed),
                          ),
                        );
                        break;
                    }
                  }
                } finally {
                  ref.read(isSyncingProvider.notifier).update((s) => false);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_download),
              title: Text(context.l10n.downloadFromServer),
              subtitle: Text(context.l10n.downloadDescription),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.pop(ctx);
                ref.read(isSyncingProvider.notifier).update((s) => true);
                try {
                  final syncService = DashboardSyncService();
                  final syncResult = await syncService.syncFromServer();

                  switch (syncResult) {
                    case Ok(value: final remoteDashboards):
                      if (remoteDashboards.isNotEmpty) {
                        final remote = remoteDashboards.first;
                        if (remote['widgets'] != null) {
                          try {
                            final widgets = (remote['widgets'] as List)
                                .map(
                                  (w) => WidgetInstance.fromJson(
                                    Map<String, dynamic>.from(w as Map),
                                  ),
                                )
                                .toList();
                            ref
                                .read(dashboardWidgetsProvider.notifier)
                                .setWidgets(widgets);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(context.l10n.layoutDownloaded),
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Download fehlgeschlagen: $e'),
                              ),
                            );
                          }
                        }
                      } else {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.noLayoutOnServer),
                          ),
                        );
                      }
                      break;
                    case Err(error: final e):
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(e ?? context.l10n.downloadFailed),
                        ),
                      );
                      break;
                  }
                } finally {
                  ref.read(isSyncingProvider.notifier).update((s) => false);
                }
              },
            ),
          ],
        ),
      );
    },
  );
}
