import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:widgetly/core/models/result.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/dashboard/data/dashboard_sync_service.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/generated/app_localizations_extension.dart';

const _uuid = Uuid();

void showImportLayoutDialog(BuildContext context, WidgetRef ref) {
  unawaited(showDialog<void>(
    context: context,
    builder: (_) => const ImportLayoutDialog(),
  ));
}

/// Lets the user paste a shared layout. Replacing the dashboard can be undone.
class ImportLayoutDialog extends ConsumerStatefulWidget {
  const ImportLayoutDialog({super.key});

  @override
  ConsumerState<ImportLayoutDialog> createState() => _ImportLayoutDialogState();
}

class _ImportLayoutDialogState extends ConsumerState<ImportLayoutDialog> {
  // Owned by the state, so the text survives rebuilds (for example when the
  // keyboard opens) and the controller is disposed with the dialog.
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _import() {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    Navigator.pop(context);

    final result = ref.read(dashboardSyncServiceProvider).importLayout(_controller.text);
    switch (result) {
      case Ok(value: final imported):
        final items = imported['widgets'];
        if (items is! List) return;
        try {
          final widgets = [
            for (final item in items)
              WidgetInstance.fromJson(Map<String, dynamic>.from(item as Map))
                  .copyWith(id: _uuid.v4()),
          ];
          ref.read(dashboardWidgetsProvider.notifier).setWidgets(widgets);
          messenger.showSnackBar(SnackBar(content: Text(l10n.layoutImported)));
        } on Object catch (e) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.importFailed(e.toString()))),
          );
        }
      case Err(error: final e):
        messenger.showSnackBar(SnackBar(content: Text(e)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.importLayoutTitle),
      content: TextField(
        key: const Key('import_layout_field'),
        controller: _controller,
        maxLines: 10,
        decoration: InputDecoration(hintText: context.l10n.pasteLayoutHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: _import,
          child: Text(context.l10n.importLayout),
        ),
      ],
    );
  }
}
