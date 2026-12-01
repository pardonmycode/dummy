import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';

/// Provider for the map tile provider.
/// Returns a real OSM tile provider by default; override in tests with a mock.
final tileProviderProvider = Provider<TileProvider>((ref) {
  return NetworkTileProvider(
    headers: {
      'User-Agent': 'Widgetly/1.0 (com.widgetly.widgetly)',
    },
  );
});
