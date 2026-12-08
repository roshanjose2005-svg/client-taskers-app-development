class SelectedLocation {
  const SelectedLocation({
    required this.latitude,
    required this.longitude,
    required this.title,
    required this.address,
  });

  final double latitude;
  final double longitude;
  final String title;
  final String address;

  SelectedLocation copyWith({
    double? latitude,
    double? longitude,
    String? title,
    String? address,
  }) {
    return SelectedLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      title: title ?? this.title,
      address: address ?? this.address,
    );
  }
}
