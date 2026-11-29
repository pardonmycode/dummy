import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/generated/app_localizations.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/domain/dashboard_sync_service.dart';
import 'package:widgetly/features/dashboard/ui/views/providers.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

void showImportLayoutDialog(
  BuildContext context,
  WidgetRef ref,
) {
  showDialog(
    context: context,
    builder: (ctx) {
      final controller = TextEditingController();
      return AlertDialog(
        title: Text(context.l10n.editDashboard),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: context.l10n.searchWidgets,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final syncService = DashboardSyncService();
              final importResult = syncService.importLayout(controller.text);

              switch (importResult) {
                case Ok(value: final imported):
                  if (imported['widgets'] != null) {
                    try {
                      final widgets = (imported['widgets'] as List)
                          .map(
                            (w) {
                              final json = Map<String, dynamic>.from(w as Map);
                              final instance = WidgetInstance.fromJson(json);
                              return instance.copyWith(id: _uuid.v4());
                            },
                          )
                          .toList();
                      ref
                          .read(dashboardWidgetsProvider.notifier)
                          .setWidgets(widgets);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.layoutImported)),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Import fehlgeschlagen: $e')),
                      );
                    }
                  }
                  break;
                case Err(error: final e):
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e ?? 'Ungültiges JSON-Format')),
                  );
                  break;
              }
            },
            child: Text(context.l10n.importLayout),
          ),
        ],
      );
    },
  );
}
