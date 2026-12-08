import 'package:geocoding/geocoding.dart';

import '../models/selected_location.dart';

/// Reverse-geocoding abstraction used by the location map screen.
///
/// Uses the platform geocoder (Android/iOS).
/// Does not call OpenStreetMap Nominatim and does not provide autocomplete.
abstract class GeocodingService {
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}

class PlatformGeocodingService implements GeocodingService {
  const PlatformGeocodingService();

  // Geocoding 5.x requires an instance of the Geocoding class.
  static final Geocoding _geocoding = Geocoding();

  @override
  Future<SelectedLocation> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) {
        return _fallback(latitude, longitude);
      }

      final place = placemarks.first;

      final title = _firstNonEmpty([
            place.locality,
            place.subLocality,
            place.subAdministrativeArea,
            place.administrativeArea,
            place.name,
          ]) ??
          'Selected location';

      final addressParts = <String>[
        if (_isUseful(place.street) && place.street != title)
          place.street!,
        if (_isUseful(place.subLocality) && place.subLocality != title)
          place.subLocality!,
        if (_isUseful(place.locality) && place.locality != title)
          place.locality!,
        if (_isUseful(place.administrativeArea) &&
            place.administrativeArea != title)
          place.administrativeArea!,
        if (_isUseful(place.country)) place.country!,
      ];

      final address = addressParts.isEmpty
          ? '${latitude.toStringAsFixed(5)}, '
              '${longitude.toStringAsFixed(5)}'
          : addressParts.join(', ');

      return SelectedLocation(
        latitude: latitude,
        longitude: longitude,
        title: title,
        address: address,
      );
    } catch (e) {
      return _fallback(latitude, longitude);
    }
  }

  SelectedLocation _fallback(double latitude, double longitude) {
    return SelectedLocation(
      latitude: latitude,
      longitude: longitude,
      title: 'Selected location',
      address:
          '${latitude.toStringAsFixed(5)}, '
          '${longitude.toStringAsFixed(5)}',
    );
  }

  String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      if (_isUseful(value)) return value!.trim();
    }
    return null;
  }

  bool _isUseful(String? value) {
    if (value == null) return false;

    final trimmed = value.trim();

    return trimmed.isNotEmpty && trimmed.toLowerCase() != 'null';
  }
}