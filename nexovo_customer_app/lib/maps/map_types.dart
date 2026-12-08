/// Provider-agnostic geographic coordinate.
///
/// Keep map screens and services on this type so MapLibre, Google Maps,
/// or another SDK can be swapped without rewriting UI logic.
class AppLatLng {
  const AppLatLng(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  String toString() => 'AppLatLng($latitude, $longitude)';

  @override
  bool operator ==(Object other) {
    return other is AppLatLng &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// Provider-agnostic camera snapshot.
class AppCameraPosition {
  const AppCameraPosition({
    required this.target,
    this.zoom = 14,
  });

  final AppLatLng target;
  final double zoom;
}

/// Handle used by screens to move the camera without knowing the SDK.
abstract class AppMapController {
  AppCameraPosition? get cameraPosition;

  Future<void> animateTo(
    AppLatLng target, {
    double? zoom,
    Duration duration = const Duration(milliseconds: 600),
  });
}
