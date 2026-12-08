import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../maps/app_map_view.dart';
import '../../maps/map_types.dart';
import '../../models/account_store.dart';
import '../../services/geocoding_service.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({
    super.key,
    this.existingAddress,
  });

  final SavedAddressItem? existingAddress;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color screenBg = Color(0xFFF8FAFD);

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  static const List<String> _labels = ['Home', 'Work', 'Other'];

  late final TextEditingController _line1Controller;
  late final TextEditingController _line2Controller;
  late final TextEditingController _phoneController;
  late String _selectedLabel;
  late double _latitude;
  late double _longitude;

  bool get _isEditing => widget.existingAddress != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAddress;
    _line1Controller = TextEditingController(
      text: existing?.addressLine1 ?? '',
    );
    _line2Controller = TextEditingController(
      text: existing?.addressLine2 ?? '',
    );
    _phoneController = TextEditingController(
      text: existing?.phone ?? '',
    );
    _selectedLabel = existing?.label ?? 'Home';
    _latitude = existing?.latitude ?? 9.9312;
    _longitude = existing?.longitude ?? 76.2673;
  }

  @override
  void dispose() {
    _line1Controller.dispose();
    _line2Controller.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _openMapPicker() async {
    final result = await showModalBottomSheet<({String line1, String line2, double lat, double lng})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _AddressMapPickerSheet(
        initialLatitude: _latitude,
        initialLongitude: _longitude,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _line1Controller.text = result.line1;
        _line2Controller.text = result.line2;
        _latitude = result.lat;
        _longitude = result.lng;
      });
    }
  }

  void _save() {
    final line1 = _line1Controller.text.trim();
    final line2 = _line2Controller.text.trim();
    final phone = _phoneController.text.trim();

    if (line1.isEmpty && line2.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter address details')),
      );
      return;
    }

    final effectivePhone = phone.isEmpty ? '+91 9876543219' : phone;

    if (_isEditing) {
      SavedAddressesStore.instance.updateAddress(
        widget.existingAddress!.copyWith(
          label: _selectedLabel,
          addressLine1: line1,
          addressLine2: line2,
          phone: effectivePhone,
          latitude: _latitude,
          longitude: _longitude,
        ),
      );
    } else {
      SavedAddressesStore.instance.addAddress(
        label: _selectedLabel,
        addressLine1: line1,
        addressLine2: line2,
        phone: effectivePhone,
        latitude: _latitude,
        longitude: _longitude,
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AddAddressScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: Colors.black87,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    _isEditing ? 'Edit Address' : 'Add New Address',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Address Details',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _openMapPicker,
                          icon: const Icon(
                            Icons.my_location_rounded,
                            size: 16,
                            color: AddAddressScreen.primaryBlue,
                          ),
                          label: Text(
                            'Pick on Map',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AddAddressScreen.primaryBlue,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _AddressInputField(
                      controller: _line1Controller,
                      hintText: 'Address line 1',
                    ),
                    const SizedBox(height: 12),
                    _AddressInputField(
                      controller: _line2Controller,
                      hintText: 'Address line 2',
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Phone Number',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _AddressInputField(
                      controller: _phoneController,
                      hintText: 'Enter your phone number',
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Add Address Label',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: _labels.map((label) {
                        final selected = _selectedLabel == label;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () => setState(() => _selectedLabel = label),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 92,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? AddAddressScreen.primaryBlue
                                      : const Color(0xFFE2E8F0),
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Text(
                                label,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected
                                      ? AddAddressScreen.primaryBlue
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Save CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AddAddressScreen.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    _isEditing ? 'Save Changes' : 'Save Address',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressInputField extends StatelessWidget {
  const _AddressInputField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          fontSize: 13.5,
          color: const Color(0xFF94A3B8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AddAddressScreen.primaryBlue,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

class _AddressMapPickerSheet extends StatefulWidget {
  const _AddressMapPickerSheet({
    required this.initialLatitude,
    required this.initialLongitude,
  });

  final double initialLatitude;
  final double initialLongitude;

  @override
  State<_AddressMapPickerSheet> createState() => _AddressMapPickerSheetState();
}

class _AddressMapPickerSheetState extends State<_AddressMapPickerSheet> {
  final PlatformGeocodingService _geocoding = const PlatformGeocodingService();
  late AppLatLng _pin;
  String _line1 = 'MG Road, Kochi';
  String _line2 = 'Panampilly Nagar, Kochi, Kerala';
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    _pin = AppLatLng(widget.initialLatitude, widget.initialLongitude);
    _resolve(_pin);
  }

  Future<void> _resolve(AppLatLng target) async {
    setState(() => _resolving = true);
    final loc = await _geocoding.reverseGeocode(
      latitude: target.latitude,
      longitude: target.longitude,
    );
    if (!mounted) return;
    setState(() {
      _pin = target;
      _line1 = loc.title;
      _line2 = loc.address;
      _resolving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Select Service Location',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Stack(
                children: [
                  AppMapView(
                    initialCameraPosition: AppCameraPosition(
                      target: _pin,
                      zoom: 14,
                    ),
                    onCameraIdle: _resolve,
                  ),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 32),
                      child: Icon(
                        Icons.location_on,
                        size: 40,
                        color: AddAddressScreen.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _resolving ? 'Resolving address...' : _line1,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _line2,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, (
                          line1: _line1,
                          line2: _line2,
                          lat: _pin.latitude,
                          lng: _pin.longitude,
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AddAddressScreen.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        'Use This Location',
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
