import 'package:material_ui/material_ui.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/types/quick_notes/quick_notes_data.dart';

/// Quick notes widget - text, voice, and photo notes.
class QuickNotesWidget extends WidgetDefinition<QuickNotesData> {
  @override
  String get id => 'quick_notes';

  @override
  String get name => 'Schnellnotizen';

  @override
  String get description => 'Text-, Sprach- und Fotonotizen';

  @override
  String get category => 'Produktivität';

  @override
  Map<String, dynamic> get sampleData => const {
    'notes': [
      {
        'content': 'Einkaufsliste: Milch, Brot, Eier',
        'type': 'text',
        'tags': ['einkaufen'],
      },
      {
        'content': 'Meeting-Notes: Deadline verschoben auf Freitag',
        'type': 'text',
        'tags': ['arbeit'],
      },
      {
        'content': 'Gespräch mit Dr. Schmidt',
        'type': 'voice',
        'timestamp': '10:30',
      },
    ],
  };

  @override
  IconData get icon => Icons.sticky_note_2;

  @override
  Color get color => Colors.amber;

  @override
  WidgetSize get defaultSize => WidgetSize.medium;

  @override
  Set<WidgetSize> get supportedSizes => {WidgetSize.medium, WidgetSize.large};

  @override
  QuickNotesData parseData(WidgetData? data) =>
      parseTyped(data, QuickNotesData.fromJson, const QuickNotesData());


  @override
  Widget buildView(
    BuildContext context,
    QuickNotesData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final notes = data.notes;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Notes list
          if (notes.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.sticky_note_2, size: 48, color: context.colors.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text(l10n.notesEmpty, style: AppTheme.bodySmall),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                final content = note.content;
                final type = note.type;
                final timestamp = note.timestamp;
                final tags = note.tags;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _noteIcon(type),
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(content, style: AppTheme.bodyMedium),
                            ),
                          ],
                        ),
                        if (tags.isNotEmpty || timestamp.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                ...tags.map((tag) {
                                  final tagStr = tag;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        tagStr,
                                        style: AppTheme.labelSmall,
                                      ),
                                    ),
                                  );
                                }),
                                if (timestamp.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: Text(
                                      timestamp,
                                      style: AppTheme.labelSmall,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  IconData _noteIcon(String type) {
    switch (type) {
      case 'voice':
        return Icons.mic;
      case 'photo':
        return Icons.photo;
      case 'link':
        return Icons.link;
      default:
        return Icons.text_fields;
    }
  }
}
