import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../map_provider_config.dart';
import '../map_types.dart';

/// MapLibre + OpenFreeMap implementation of [AppMapView].
///
/// All MapLibre imports stay in this file (and its controller wrapper).
class MapLibreMapView extends StatefulWidget {
  const MapLibreMapView({
    super.key,
    required this.config,
    required this.initialCameraPosition,
    this.onMapCreated,
    this.onCameraIdle,
    this.compassEnabled = false,
    this.rotateGesturesEnabled = false,
    this.tiltGesturesEnabled = false,
  });

  final MapProviderConfig config;
  final AppCameraPosition initialCameraPosition;
  final void Function(AppMapController controller)? onMapCreated;
  final void Function(AppLatLng center)? onCameraIdle;
  final bool compassEnabled;
  final bool rotateGesturesEnabled;
  final bool tiltGesturesEnabled;

  @override
  State<MapLibreMapView> createState() => _MapLibreMapViewState();
}

class _MapLibreMapViewState extends State<MapLibreMapView> {
  late final _MapLibreAppMapController _appController =
      _MapLibreAppMapController();

  @override
  Widget build(BuildContext context) {
    return MapLibreMap(
      styleString: widget.config.styleUrl,
      initialCameraPosition: CameraPosition(
        target: LatLng(
          widget.initialCameraPosition.target.latitude,
          widget.initialCameraPosition.target.longitude,
        ),
        zoom: widget.initialCameraPosition.zoom,
      ),
      trackCameraPosition: true,
      compassEnabled: widget.compassEnabled,
      rotateGesturesEnabled: widget.rotateGesturesEnabled,
      tiltGesturesEnabled: widget.tiltGesturesEnabled,
      scrollGesturesEnabled: true,
      zoomGesturesEnabled: true,
      myLocationEnabled: false,
      attributionEnabled: true,
      attributionButtonPosition: AttributionButtonPosition.bottomLeft,
      logoEnabled: false,
      onMapCreated: (controller) {
        _appController.attach(controller);
        widget.onMapCreated?.call(_appController);
      },
      onCameraIdle: () {
        final position = _appController.cameraPosition;
        if (position == null) return;
        widget.onCameraIdle?.call(position.target);
      },
    );
  }
}

class _MapLibreAppMapController implements AppMapController {
  MapLibreMapController? _controller;

  void attach(MapLibreMapController controller) {
    _controller = controller;
  }

  @override
  AppCameraPosition? get cameraPosition {
    final camera = _controller?.cameraPosition;
    if (camera == null) return null;
    return AppCameraPosition(
      target: AppLatLng(camera.target.latitude, camera.target.longitude),
      zoom: camera.zoom,
    );
  }

  @override
  Future<void> animateTo(
    AppLatLng target, {
    double? zoom,
    Duration duration = const Duration(milliseconds: 600),
  }) async {
    final controller = _controller;
    if (controller == null) return;

    final currentZoom = controller.cameraPosition?.zoom ?? zoom ?? 14;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(target.latitude, target.longitude),
          zoom: zoom ?? currentZoom,
        ),
      ),
      duration: duration,
    );
  }
}
