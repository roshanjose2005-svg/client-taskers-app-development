import 'package:flutter/material.dart';

import '../../models/selected_location.dart';

/// Temporary destination for Confirm & Proceed until the real Home is built.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({
    super.key,
    required this.location,
  });

  final SelectedLocation location;

  static const Color primaryBlue = Color(0xFF316192);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Home'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Location confirmed',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF050505),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              location.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              location.address,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: Color(0xFF050505),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${location.latitude.toStringAsFixed(6)}, '
              '${location.longitude.toStringAsFixed(6)}',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
            const Spacer(),
            const Text(
              'Full Home screen coming next.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
