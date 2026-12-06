import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';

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

  unawaited(showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.l10n.shareLayout),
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
          label: Text(context.l10n.copy),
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
  ));
}
