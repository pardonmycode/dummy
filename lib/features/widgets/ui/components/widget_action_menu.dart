import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';

import 'package:widgetly/features/widgets/framework/widget_definition.dart';

/// Standardized action menu for all widget cards.
/// Provides consistent actions: open details, share, save favorite, refresh, configure, remove.
class WidgetActionMenu extends StatelessWidget {
  final WidgetAction? action;
  final VoidCallback? onOpen;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onRefresh;
  final VoidCallback? onConfigure;
  final VoidCallback? onRemove;

  const WidgetActionMenu({
    super.key,
    this.action,
    this.onOpen,
    this.onShare,
    this.onSave,
    this.onRefresh,
    this.onConfigure,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (action != null) {
      // Single action button
      return IconButton(
        icon: Icon(_actionIcon(action!), size: 14),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        onPressed: _actionHandler(action!),
      );
    }

    // Popup menu with all actions
    return PopupMenuButton<WidgetAction>(
      icon: const Icon(Icons.more_vert, size: 14),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      itemBuilder: (context) => [
        if (onOpen != null)
          PopupMenuItem(
            value: WidgetAction.open,
            child: ListTile(
              leading: const Icon(Icons.open_in_new, size: 18),
              title: Text(context.l10n.openDetails),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (onShare != null)
          PopupMenuItem(
            value: WidgetAction.share,
            child: ListTile(
              leading: const Icon(Icons.share, size: 18),
              title: Text(context.l10n.share),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (onSave != null)
          PopupMenuItem(
            value: WidgetAction.save,
            child: ListTile(
              leading: const Icon(Icons.favorite, size: 18),
              title: Text(context.l10n.saveFavorite),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (onRefresh != null)
          PopupMenuItem(
            value: WidgetAction.refresh,
            child: ListTile(
              leading: const Icon(Icons.refresh, size: 18),
              title: Text(context.l10n.refresh),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (onConfigure != null)
          PopupMenuItem(
            value: WidgetAction.configure,
            child: ListTile(
              leading: const Icon(Icons.settings, size: 18),
              title: Text(context.l10n.configure),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (onRemove != null)
          PopupMenuItem(
            value: WidgetAction.remove,
            child: ListTile(
              leading: const Icon(Icons.delete, size: 18),
              title: Text(context.l10n.remove),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
      ],
      onSelected: (selected) {
        _handleAction(selected);
      },
    );
  }

  IconData _actionIcon(WidgetAction action) {
    switch (action) {
      case WidgetAction.open:
        return Icons.open_in_new;
      case WidgetAction.share:
        return Icons.share;
      case WidgetAction.save:
        return Icons.favorite;
      case WidgetAction.refresh:
        return Icons.refresh;
      case WidgetAction.configure:
        return Icons.settings;
      case WidgetAction.remove:
        return Icons.delete;
    }
  }

  VoidCallback? _actionHandler(WidgetAction action) {
    switch (action) {
      case WidgetAction.open:
        return onOpen;
      case WidgetAction.share:
        return onShare;
      case WidgetAction.save:
        return onSave;
      case WidgetAction.refresh:
        return onRefresh;
      case WidgetAction.configure:
        return onConfigure;
      case WidgetAction.remove:
        return onRemove;
    }
  }

  void _handleAction(WidgetAction selected) {
    switch (selected) {
      case WidgetAction.open:
        onOpen?.call();
        break;
      case WidgetAction.share:
        onShare?.call();
        break;
      case WidgetAction.save:
        onSave?.call();
        break;
      case WidgetAction.refresh:
        onRefresh?.call();
        break;
      case WidgetAction.configure:
        onConfigure?.call();
        break;
      case WidgetAction.remove:
        onRemove?.call();
        break;
    }
  }
}