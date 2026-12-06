import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/application/dashboard_ui_state.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';

void showSyncOptions(
  BuildContext context,
  WidgetRef ref,
) {
  unawaited(showModalBottomSheet<void>(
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
                final syncedText = context.l10n.layoutSynced;
                Navigator.pop(ctx);
                ref.read(isSyncingProvider.notifier).setSyncing(true);
                try {
                  final syncService = ref.read(dashboardSyncServiceProvider);
                  final widgets = ref.read(dashboardWidgetsProvider);
                  final widgetList = widgets.value?.widgets ?? [];
                  final syncResult = await syncService.syncToServer([
                    {
                      'id': 'default',
                      'name': 'Mein Dashboard',
                      'widgets': widgetList.map((w) => w.toJson()).toList(),
                    },
                  ]);

                  switch (syncResult) {
                    case Ok():
                      messenger.showSnackBar(
                        SnackBar(content: Text(syncedText)),
                      );
                      break;
                    case Err(error: final e):
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(e),
                        ),
                      );
                      break;
                  }
                } finally {
                  ref.read(isSyncingProvider.notifier).setSyncing(false);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_download),
              title: Text(context.l10n.downloadFromServer),
              subtitle: Text(context.l10n.downloadDescription),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final downloadedText = context.l10n.layoutDownloaded;
                final noLayoutText = context.l10n.noLayoutOnServer;
                final l10n = context.l10n;
                Navigator.pop(ctx);
                ref.read(isSyncingProvider.notifier).setSyncing(true);
                try {
                  final syncService = ref.read(dashboardSyncServiceProvider);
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
                                content: Text(downloadedText),
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n.downloadFailed(e.toString()),
                                ),
                              ),
                            );
                          }
                        }
                      } else {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(noLayoutText),
                          ),
                        );
                      }
                      break;
                    case Err(error: final e):
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(e),
                        ),
                      );
                      break;
                  }
                } finally {
                  ref.read(isSyncingProvider.notifier).setSyncing(false);
                }
              },
            ),
          ],
        ),
      );
    },
  ));
}
