import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';

import 'package:widgetly/features/widgets/core/widget_registry.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/features/widgets/registry.dart';
import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/core/theme/theme.dart';


class WidgetCatalogPage extends ConsumerStatefulWidget {
  const WidgetCatalogPage({super.key});

  @override
  ConsumerState<WidgetCatalogPage> createState() => _WidgetCatalogPageState();
}

class _WidgetCatalogPageState extends ConsumerState<WidgetCatalogPage> {
  String _searchQuery = '';
  String? _selectedCategory;

  WidgetRegistry get registry => ref.read(widgetRegistryProvider);

  List<String> get categories {
    final cats = registry.getCategories();
    cats.sort();
    return cats;
  }

  List<WidgetDefinition<dynamic>> get filteredWidgets {
    List<WidgetDefinition<dynamic>> widgets;
    if (_selectedCategory != null) {
      widgets = registry.getByCategory(_selectedCategory!);
    } else {
      widgets = registry.getAll();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      widgets = widgets.where((w) {
        return w.name.toLowerCase().contains(query) ||
            w.description.toLowerCase().contains(query);
      }).toList();
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final widgets = filteredWidgets;
    final cats = categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.widgetCatalog),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Widgets suchen...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Category filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: Text(context.l10n.all),
                  selected: _selectedCategory == null,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = null;
                    });
                  },
                ),
                ...cats.map((cat) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? cat : null;
                      });
                    },
                  ),
                )),
              ],
            ),
          ),

          // Widget grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: widgets.length,
              itemBuilder: (context, index) {
                final widget = widgets[index];
                return _buildCatalogItem(context, widget);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogItem(BuildContext context, WidgetDefinition<dynamic> widget) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Widget icon and name
            Row(
              children: [
                Icon(widget.icon, color: widget.color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.description,
              style: const TextStyle(fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              widget.category,
              style: TextStyle(
                fontSize: 11,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            // Preview button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showPreview(context, widget),
                icon: const Icon(Icons.visibility, size: 16),
                label: Text(context.l10n.preview, style: const TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPreview(BuildContext context, WidgetDefinition<dynamic> widget) {
    final widgetData = WidgetData(
      data: widget.sampleData,
      generatedAt: DateTime.now(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(widget.name),
          content: SizedBox(
            width: 300,
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: context.colors.outlineVariant),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: widget.buildViewFromData(
                  context,
                  widgetData,
                  WidgetDataState.ready,
                  const WidgetConfig({}),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.l10n.close),
            ),
            ElevatedButton.icon(
              onPressed: () {
                ref
                    .read(dashboardWidgetsProvider.notifier)
                    .addWidget(widget.id);
                Navigator.pop(dialogContext);
                // Opened directly by URL, there is no page to go back to
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
              icon: const Icon(Icons.add),
              label: Text(context.l10n.add),
            ),
          ],
        );
      },
    );
  }
}
