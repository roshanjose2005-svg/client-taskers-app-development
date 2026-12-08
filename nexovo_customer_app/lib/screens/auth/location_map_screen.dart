import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../maps/app_map_view.dart';
import '../../maps/map_provider_config.dart';
import '../../maps/map_types.dart';
import '../../models/selected_location.dart';
import '../../services/geocoding_service.dart';
import '../home/home_screen.dart';

class LocationMapScreen extends StatefulWidget {
  const LocationMapScreen({
    super.key,
    this.initialPosition,
    this.geocodingService = const PlatformGeocodingService(),
  });

  /// When provided (Allow location flow), the map opens on this GPS point.
  final Position? initialPosition;

  final GeocodingService geocodingService;

  /// Default camera when the user enters location manually (Kannur area).
  static const AppLatLng defaultTarget = AppLatLng(11.8745, 75.3704);

  @override
  State<LocationMapScreen> createState() => _LocationMapScreenState();
}

class _LocationMapScreenState extends State<LocationMapScreen> {
  static const Color screenBg = Color(0xFFF8FAFC);
  static const Color muted = Color(0xFF384959);

  late AppLatLng _selectedCoordinate;
  AppMapController? _mapController;
  SelectedLocation? _selectedLocation;
  bool _isResolvingAddress = false;
  bool _isRecentering = false;
  final TextEditingController _searchController = TextEditingController();

  int _geocodeRequestId = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPosition;
    _selectedCoordinate = initial == null
        ? LocationMapScreen.defaultTarget
        : AppLatLng(initial.latitude, initial.longitude);
    _selectedLocation = SelectedLocation(
      latitude: _selectedCoordinate.latitude,
      longitude: _selectedCoordinate.longitude,
      title: 'Selected location',
      address: 'Resolving address…',
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _resolveAddress(AppLatLng coordinate) async {
    final requestId = ++_geocodeRequestId;
    setState(() {
      _selectedCoordinate = coordinate;
      _isResolvingAddress = true;
    });

    final result = await widget.geocodingService.reverseGeocode(
      latitude: coordinate.latitude,
      longitude: coordinate.longitude,
    );

    if (!mounted || requestId != _geocodeRequestId) return;

    setState(() {
      _selectedLocation = result;
      _isResolvingAddress = false;
    });
  }

  Future<void> _onCameraIdle(AppLatLng center) async {
    await _resolveAddress(center);
  }

  Future<void> _recenterToGps() async {
    setState(() => _isRecentering = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission is required.')),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final target = AppLatLng(position.latitude, position.longitude);
      await _mapController?.animateTo(target, zoom: 15);
      await _resolveAddress(target);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get current location.')),
      );
    } finally {
      if (mounted) setState(() => _isRecentering = false);
    }
  }

  void _confirmAndProceed() {
    final location = _selectedLocation;
    if (location == null || _isResolvingAddress) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(location: location),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = _selectedLocation;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: screenBg,
      body: Stack(
        children: [
          // Full-bleed interactive map
          Positioned.fill(
            child: AppMapView(
              initialCameraPosition: AppCameraPosition(
                target: _selectedCoordinate,
                zoom: 14,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                unawaited(_resolveAddress(_selectedCoordinate));
              },
              onCameraIdle: _onCameraIdle,
            ),
          ),

          // Fixed center selection marker (map moves underneath)
          const IgnorePointer(
            child: Center(
              child: _CenterSelectionMarker(),
            ),
          ),

          // Top: back + search
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(
                children: [
                  _BackButton(onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SearchBar(
                      controller: _searchController,
                      onClear: () => _searchController.clear(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom card + CTA + attribution
          Positioned(
            left: 14,
            right: 14,
            bottom: 12 + bottomInset,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: _MyLocationButton(
                    isLoading: _isRecentering,
                    onTap: _isRecentering ? null : _recenterToGps,
                  ),
                ),
                const SizedBox(height: 12),
                _LocationBottomCard(
                  title: location?.title ?? 'Selected location',
                  address: location?.address ?? 'Resolving address…',
                  isLoading: _isResolvingAddress,
                  onConfirm: _isResolvingAddress ? null : _confirmAndProceed,
                ),
                const SizedBox(height: 8),
                Text(
                  MapProviderConfig.active.attributionText,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: muted.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterSelectionMarker extends StatelessWidget {
  const _CenterSelectionMarker();

  static const Color brandBlue = Color(0xFF316192);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 202,
      height: 199,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 202,
            height: 199,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brandBlue.withValues(alpha: 0.2),
              border: Border.all(color: brandBlue, width: 1),
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: brandBlue,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(
        side: BorderSide(color: Color(0x33384959)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 35,
          height: 35,
          child: Icon(
            Icons.arrow_back,
            size: 20,
            color: Color(0xFF050505),
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47,
      padding: const EdgeInsets.fromLTRB(13, 0, 10, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x33384959)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 20,
            color: Color(0x80050505),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: TextField(
              controller: controller,
              style: GoogleFonts.poppins(
                fontSize: 11,
                letterSpacing: 0.33,
                color: const Color(0xFF050505),
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search here your location',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 11,
                  letterSpacing: 0.33,
                  color: const Color(0x80384959),
                ),
              ),
              // Autocomplete intentionally omitted — do not use Nominatim.
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Location search will use a dedicated provider later.',
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: const Color(0x33384959),
          ),
          IconButton(
            onPressed: onClear,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(
              Icons.close,
              size: 18,
              color: Color(0x80384959),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({
    required this.onTap,
    required this.isLoading,
  });

  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.my_location,
                    size: 22,
                    color: Color(0xFF88BDF2),
                  ),
          ),
        ),
      ),
    );
  }
}

class _LocationBottomCard extends StatelessWidget {
  const _LocationBottomCard({
    required this.title,
    required this.address,
    required this.isLoading,
    required this.onConfirm,
  });

  final String title;
  final String address;
  final bool isLoading;
  final VoidCallback? onConfirm;

  static const Color brandBlue = Color(0xFF316192);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x33384959)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: Color(0xFF050505),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.54,
                    color: const Color(0xFF050505),
                  ),
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            address,
            style: GoogleFonts.poppins(
              fontSize: 14,
              letterSpacing: 0.42,
              color: const Color(0xFF050505),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: brandBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: brandBlue.withValues(alpha: 0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'Confirm & Proceed',
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.48,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
