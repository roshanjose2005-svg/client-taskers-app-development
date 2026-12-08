/// Map style + attribution for the active tile provider.
///
/// Swap [active] (or introduce a new config) when migrating off OpenFreeMap.
class MapProviderConfig {
  const MapProviderConfig({
    required this.id,
    required this.styleUrl,
    required this.attributionText,
    this.requiresApiKey = false,
  });

  final String id;
  final String styleUrl;
  final String attributionText;
  final bool requiresApiKey;

  /// OpenFreeMap public Liberty style — no API key required.
  static const openFreeMapLiberty = MapProviderConfig(
    id: 'openfreemap_liberty',
    styleUrl: 'https://tiles.openfreemap.org/styles/liberty',
    attributionText: 'OpenFreeMap © OpenMapTiles Data from OpenStreetMap',
    requiresApiKey: false,
  );

  /// Active provider for the app. Change this single field to migrate later.
  static const MapProviderConfig active = openFreeMapLiberty;
}
