import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/features/dashboard/domain/dashboard_sync_service.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';

void showShareLayoutDialog(
  BuildContext context,
  WidgetRef ref,
  List<WidgetInstance> widgets,
) {
  final syncService = ref.read(dashboardSyncServiceProvider);

  final layoutJson = syncService.exportLayout({
    'id': 'default',
    'name': 'Mein Dashboard',
    'widgets': widgets.map((w) => w.toJson()).toList(),
  });

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.l10n.editDashboard),
      content: SingleChildScrollView(
        child: SelectableText(layoutJson),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(context.l10n.close),
        ),
        TextButton.icon(
          icon: const Icon(Icons.copy),
          label: Text(context.l10n.add),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final copiedText = context.l10n.layoutCopied;
            Navigator.pop(ctx);
            await Clipboard.setData(ClipboardData(text: layoutJson));
            messenger.showSnackBar(
              SnackBar(content: Text(copiedText)),
            );
          },
        ),
      ],
    ),
  );
}
