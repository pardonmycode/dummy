import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/generated/app_localizations_extension.dart';
import 'package:widgetly/core/theme/theme.dart';
import 'package:widgetly/features/widgets/core/widget_definition.dart';
import 'package:widgetly/features/widgets/core/widget_data.dart';
import 'package:widgetly/core/theme/design_system.dart';
import 'package:widgetly/features/widgets/types/parties/party_event.dart';
import 'package:widgetly/features/widgets/types/parties/tile_provider.dart';

/// Parties widget - shows nearby events/parties on a map.
/// Uses typed PartiesData model for event data.
class PartiesWidget extends WidgetDefinition<PartiesData> {
  @override
  String get id => 'parties';

  @override
  String get name => 'Parties in der Umgebung';

  @override
  String get description => 'Events und Partys in deiner Nähe';

  @override
  String get category => 'Events';

  @override
  Map<String, dynamic> get sampleData => const {
    'events': [
      {
        'name': 'Techno Night',
        'venue': 'Berghain',
        'time': '22:00',
        'genre': 'club',
        'lat': 52.5233,
        'lng': 13.4147,
      },
      {
        'name': 'Live Musik: Indie Band',
        'venue': 'Kesselhaus',
        'time': '20:00',
        'genre': 'concert',
        'lat': 52.4965,
        'lng': 13.4251,
      },
      {
        'name': 'Sommerfest',
        'venue': 'Tempelhofer Feld',
        'time': '18:00',
        'genre': 'open air',
        'lat': 52.4707,
        'lng': 13.4075,
      },
    ],
  };

  @override
  IconData get icon => Icons.celebration_outlined;

  @override
  Color get color => AppTheme.accent;

  @override
  WidgetSize get defaultSize => WidgetSize.large;

  @override
  Set<WidgetSize> get supportedSizes => {WidgetSize.medium, WidgetSize.large};

  @override
  PartiesData parseData(WidgetData? data) {
    if (data == null) {
      return const PartiesData(events: []);
    }
    try {
      final rawEvents = data.data['events'] as List? ?? [];
      final events = <PartyEvent>[];
      
      for (final e in rawEvents) {
        if (e is Map) {
          final lat = (e['lat'] ?? e['y'] ?? 0.0) as num;
          final lng = (e['lng'] ?? e['x'] ?? 0.0) as num;
          if (lat == 0.0 && lng == 0.0) continue;
          
          events.add(PartyEvent(
            name: e['name']?.toString() ?? 'Event',
            venue: e['venue']?.toString() ?? '',
            time: e['time']?.toString() ?? '',
            lat: lat.toDouble(),
            lng: lng.toDouble(),
            genre: e['genre']?.toString(),
          ));
        }
      }
      
      return PartiesData(events: events);
    } catch (e) {
      return const PartiesData(events: []);
    }
  }

  @override
  Widget buildView(

      BuildContext context,

      PartiesData data,
    WidgetDataState state,
    WidgetConfig config, {
    void Function(String type, Map<String, dynamic> entry)? onQuickAdd,
  }) {
    final l10n = context.l10n;
    final events = data.events;

    if (events.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.celebration, size: 48, color: context.colors.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(l10n.partiesNoEvents, style: AppTheme.bodySmall),
          const SizedBox(height: 4),
          Text(l10n.partiesTryAgain, style: AppTheme.caption),
        ],
      );
    }

    // Convert event coordinates to LatLng markers
    final markers = <Marker>[];
    final locations = <LatLng>[];
    for (final e in events) {
      final point = LatLng(e.lat, e.lng);
      locations.add(point);
      markers.add(
        Marker(
          point: point,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppTheme.accent,
              shape: BoxShape.circle,
              boxShadow: AppTheme.shadowSm,
            ),
            child: Icon(
              _eventIcon(e.genre),
              size: 14,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    // Calculate map center from event locations
    LatLng mapCenter = const LatLng(52.52, 13.405); // Berlin default
    if (locations.isNotEmpty) {
      final avgLat = locations.fold(0.0, (a, b) => a + b.latitude) / locations.length;
      final avgLng = locations.fold(0.0, (a, b) => a + b.longitude) / locations.length;
      mapCenter = LatLng(avgLat, avgLng);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The map in the tile only shows the events. Dragging it would fight
        // with scrolling the dashboard, so a tap opens a full-screen map.
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            child: Stack(
              children: [
                EventMap(center: mapCenter, markers: markers, interactive: false),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      key: const Key('open_event_map'),
                      onTap: () => openEventMap(context, name, mapCenter, markers),
                      child: Semantics(button: true, label: l10n.openMap),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacingSm),
        // Event list
        Expanded(
          child: ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final e = events[index];
              return ListTileItem(
                title: e.name,
                subtitle: '${e.venue} · ${e.time}',
                leading: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    _eventIcon(e.genre),
                    size: 16,
                    color: AppTheme.accent,
                  ),
                ),
                onTap: () {
                  // Navigate to event details
                },
              );
            },
          ),
        ),
        // Source
        const SourceSection(sources: []),
      ],
    );
  }

  IconData _eventIcon(String? genre) {
    if (genre == null) return Icons.celebration;
    switch (genre.toLowerCase()) {
      case 'concert':
      case 'musik':
        return Icons.music_note;
      case 'club':
        return Icons.nightlife;
      case 'party':
        return Icons.celebration;
      case 'festival':
        return Icons.festival;
      case 'open air':
        return Icons.outdoor_grill;
      default:
        return Icons.celebration;
    }
  }
}

/// Opens the events on a full-screen map that can be moved and zoomed.
void openEventMap(
  BuildContext context,
  String title,
  LatLng center,
  List<Marker> markers,
) {
  unawaited(Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: EventMap(center: center, markers: markers, interactive: true),
      ),
    ),
  ));
}

/// OpenStreetMap with event markers and the attribution OSM requires.
class EventMap extends ConsumerWidget {
  const EventMap({
    super.key,
    required this.center,
    required this.markers,
    required this.interactive,
  });

  final LatLng center;
  final List<Marker> markers;
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13.0,
        minZoom: 3.0,
        maxZoom: 18.0,
        interactionOptions: InteractionOptions(
          flags: interactive
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          // No {s} subdomains: OSM asks clients to use this single host
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.widgetly.widgetly',
          maxZoom: 19,
          tileProvider: ref.watch(tileProviderProvider),
        ),
        MarkerLayer(markers: markers),
        _OsmAttribution(compact: !interactive),
      ],
    );
  }
}

/// The credit OpenStreetMap requires, always visible. The tile uses the
/// short form "© OpenStreetMap", which the OSM guidelines allow for small maps.
class _OsmAttribution extends StatelessWidget {
  const _OsmAttribution({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = compact ? '© OpenStreetMap' : '© ${context.l10n.mapAttribution}';
    return Align(
      alignment: Alignment.bottomRight,
      child: ColoredBox(
        color: context.colors.surface.withValues(alpha: 0.8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          child: Text(
            text,
            key: const Key('osm_attribution'),
            style: AppTheme.caption.copyWith(color: context.colors.onSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
