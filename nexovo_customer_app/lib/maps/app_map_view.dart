import 'package:flutter/material.dart';

import 'map_provider_config.dart';
import 'map_types.dart';
import 'providers/maplibre_map_view.dart';

/// Public map widget used by feature screens.
///
/// Internally delegates to the configured provider implementation so the rest
/// of the app never imports MapLibre (or Google Maps) directly.
class AppMapView extends StatelessWidget {
  const AppMapView({
    super.key,
    required this.initialCameraPosition,
    this.onMapCreated,
    this.onCameraIdle,
    this.compassEnabled = false,
    this.rotateGesturesEnabled = false,
    this.tiltGesturesEnabled = false,
  });

  final AppCameraPosition initialCameraPosition;
  final void Function(AppMapController controller)? onMapCreated;
  final void Function(AppLatLng center)? onCameraIdle;
  final bool compassEnabled;
  final bool rotateGesturesEnabled;
  final bool tiltGesturesEnabled;

  @override
  Widget build(BuildContext context) {
    return MapLibreMapView(
      config: MapProviderConfig.active,
      initialCameraPosition: initialCameraPosition,
      onMapCreated: onMapCreated,
      onCameraIdle: onCameraIdle,
      compassEnabled: compassEnabled,
      rotateGesturesEnabled: rotateGesturesEnabled,
      tiltGesturesEnabled: tiltGesturesEnabled,
    );
  }
}