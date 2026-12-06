import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';
import 'package:widgetly/features/widgets/ui/card/widget_action_menu.dart';

/// Base card wrapper for all widgets with header, states, and actions.
///
/// Tiles have a fixed size in the grid, so text grows with the system font
/// only up to [maxTextScale] (iOS home screen widgets stop at about the
/// same size). Everything else in the app scales fully.
class WidgetCard extends ConsumerWidget {
  static const maxTextScale = 1.35;

  final WidgetDefinition<dynamic> definition;
  final WidgetInstance instance;
  final WidgetData? data;
  final WidgetDataState state;
  final WidgetConfig config;
  final VoidCallback? onRefresh;
  final VoidCallback? onConfigure;
  final VoidCallback? onRemove;
  final VoidCallback? onOpen;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final void Function(String type, Map<String, dynamic> entry)? onQuickAdd;

  const WidgetCard({
    super.key,
    required this.definition,
    required this.instance,
    this.data,
    required this.state,
    required this.config,
    this.onRefresh,
    this.onConfigure,
    this.onRemove,
    this.onOpen,
    this.onShare,
    this.onSave,
    this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = scheme.surface;
    final border = scheme.outline;
    final subColor = scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      label: context.l10n.widgetCardSemantics(
        definition.name,
        _stateText(context, state),
      ),
      child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: border, width: 1),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingSm),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: border, width: 0.5)),
            ),
            child: Row(
              children: [
                Icon(definition.icon, size: 16, color: subColor),
                const SizedBox(width: AppTheme.spacingXs),
                Expanded(
                  child: Text(
                    definition.name,
                    style: AppTheme.label.copyWith(color: subColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStateIndicator(context, state),
                // Standardized action menu
                WidgetActionMenu(
                  onOpen: onOpen,
                  onShare: onShare,
                  onSave: onSave,
                  onRefresh: onRefresh,
                  onConfigure: onConfigure,
                  onRemove: onRemove,
                ),
              ],
            ),
          ),
          // Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingSm),
              child: _buildBody(context, ref),
            ),
          ),
          // Footer with sources
          if (data?.sources.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingSm,
                vertical: AppTheme.spacingXs,
              ),
              child: Text(
                context.l10n.source(_getSourceName(context, data!)),
                style: AppTheme.caption.copyWith(color: subColor),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    ),
    ),
    );
  }

  static String _stateText(BuildContext context, WidgetDataState state) {
    final l10n = context.l10n;
    return switch (state) {
      WidgetDataState.loading => l10n.stateLoading,
      WidgetDataState.stale => l10n.stateStale,
      WidgetDataState.error => l10n.stateError,
      WidgetDataState.empty => l10n.stateEmpty,
      WidgetDataState.offline => l10n.offlineCached,
      WidgetDataState.ready => l10n.stateReady,
    };
  }

  Widget _buildStateIndicator(BuildContext context, WidgetDataState state) {
    switch (state) {
      case WidgetDataState.loading:
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 4),
          child: const CircularProgressIndicator(strokeWidth: 2),
        );
      case WidgetDataState.stale:
        return Icon(
          Icons.access_time,
          size: 12,
          color: context.appColors.warning,
          semanticLabel: context.l10n.stateStale,
        );
      case WidgetDataState.error:
        return Icon(
          Icons.error,
          size: 12,
          color: context.colors.error,
          semanticLabel: context.l10n.stateError,
        );
      case WidgetDataState.offline:
        return Icon(
          Icons.cloud_off,
          size: 12,
          color: context.appColors.warning,
          semanticLabel: context.l10n.offlineCached,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  String _getSourceName(BuildContext context, WidgetData data) {
    if (data.sources.isEmpty) return context.l10n.unknown;
    final firstSource = data.sources.first;
    final name = firstSource['name'];
    if (name == null) return context.l10n.unknown;
    return name.toString();
  }

  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final body = WidgetStateView(
      definition: definition,
      data: data,
      state: state,
      config: config,
      onQuickAdd: onQuickAdd,
    );

    // Wrap with RefreshIndicator for pull-to-refresh if onRefresh is provided
    if (onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () async {
          onRefresh!();
        },
        color: definition.color,
        child: body,
      );
    }

    return body;
  }
}

/// The body of a widget for its state: a spinner, an error, "no data", or
/// the widget's own view. Used by the tile and the detail page.
class WidgetStateView extends StatelessWidget {
  const WidgetStateView({
    super.key,
    required this.definition,
    required this.data,
    required this.state,
    required this.config,
    this.onQuickAdd,
  });

  final WidgetDefinition<dynamic> definition;
  final WidgetData? data;
  final WidgetDataState state;
  final WidgetConfig config;
  final void Function(String type, Map<String, dynamic> entry)? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      WidgetDataState.loading =>
        const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      WidgetDataState.error => _message(
          context,
          Icons.error_outline,
          context.colors.error,
          context.l10n.errorLoading,
        ),
      WidgetDataState.empty => _message(
          context,
          Icons.inbox,
          context.colors.onSurfaceVariant,
          context.l10n.noData,
        ),
      // Offline and stale show the saved data; the header says so
      _ => definition.buildViewFromData(
          context,
          data,
          state,
          config,
          onQuickAdd: onQuickAdd,
        ),
    };
  }

  Widget _message(BuildContext context, IconData icon, Color color, String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(text, style: AppTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Show configuration form for a widget.
void showWidgetConfigDialog({
  required BuildContext context,
  required WidgetDefinition<dynamic> definition,
  required WidgetInstance instance,
  required void Function(String id, Map<String, dynamic> config) onConfigSaved,
}) {
  if (definition.configFields.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.noConfigFor(definition.name))),
    );
    return;
  }

  unawaited(showDialog<void>(
    context: context,
    builder: (_) => WidgetConfigDialog(
      definition: definition,
      instance: instance,
      onConfigSaved: onConfigSaved,
    ),
  ));
}

/// The configuration form. It owns its text controllers, so they are
/// disposed only after the dialog has fully closed, however it was closed.
class WidgetConfigDialog extends StatefulWidget {
  const WidgetConfigDialog({
    super.key,
    required this.definition,
    required this.instance,
    required this.onConfigSaved,
  });

  final WidgetDefinition<dynamic> definition;
  final WidgetInstance instance;
  final void Function(String id, Map<String, dynamic> config) onConfigSaved;

  @override
  State<WidgetConfigDialog> createState() => _WidgetConfigDialogState();
}

class _WidgetConfigDialogState extends State<WidgetConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    for (final field in widget.definition.configFields)
      field.key: TextEditingController(
        text: (widget.instance.config[field.key] ?? field.defaultValue)?.toString() ?? '',
      ),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final config = Map<String, dynamic>.from(widget.instance.config);
    for (final field in widget.definition.configFields) {
      final value = _controllers[field.key]!.text;
      config[field.key] = switch (field.type) {
        'number' => double.tryParse(value) ?? field.defaultValue,
        'bool' => value == 'true',
        _ => value,
      };
    }
    widget.onConfigSaved(widget.instance.id, config);
    Navigator.pop(context);
  }

  Widget _buildInput(WidgetConfigField field) {
    final controller = _controllers[field.key]!;
    if (field.type == 'select' && field.options != null) {
      return DropdownButtonFormField<String>(
        initialValue: controller.text.isEmpty ? null : controller.text,
        items: [
          for (final option in field.options!)
            DropdownMenuItem<String>(
              value: option['value']?.toString(),
              child: Text(option['label']?.toString() ?? ''),
            ),
        ],
        onChanged: (value) => setState(() => controller.text = value ?? ''),
      );
    }
    if (field.type == 'bool') {
      return SwitchListTile(
        title: const SizedBox.shrink(),
        contentPadding: EdgeInsets.zero,
        value: controller.text == 'true',
        onChanged: (value) => setState(() => controller.text = value.toString()),
      );
    }
    return TextFormField(
      controller: controller,
      keyboardType:
          field.type == 'number' ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: field.defaultValue?.toString(),
        suffixText: field.unit,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return context.l10n.pleaseEnter;
        if (field.type == 'number' && double.tryParse(value) == null) {
          return context.l10n.invalidNumber;
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.configFor(widget.definition.name)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final field in widget.definition.configFields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(field.label, style: AppTheme.labelMedium),
                      if (field.description != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(field.description!, style: AppTheme.caption),
                        ),
                      _buildInput(field),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _save,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
