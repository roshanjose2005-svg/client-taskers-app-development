import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../taskers/taskers_list_screen.dart';

class ServiceModel {
  const ServiceModel({
    required this.id,
    required this.title,
    required this.startingPrice,
    required this.imageAsset,
    this.pricePrefix = 'Starting from',
  });

  final String id;
  final String title;
  final int startingPrice;
  final String imageAsset;
  final String pricePrefix;
}

class PopularServicesScreen extends StatelessWidget {
  const PopularServicesScreen({
    super.key,
    this.screenTitle = 'Recommended Services',
  });

  final String screenTitle;

  static const Color primaryBlue = Color(0xFF2E6396);
  static const Color screenBg = Color(0xFFF8FAFD);

  static const List<ServiceModel> services = [
    ServiceModel(
      id: 'gardening',
      title: 'Gardening',
      startingPrice: 399,
      imageAsset: 'assets/images/service_gardening.png',
    ),
    ServiceModel(
      id: 'carpentry',
      title: 'Carpentry',
      startingPrice: 299,
      imageAsset: 'assets/images/service_carpentry.png',
    ),
    ServiceModel(
      id: 'plumbing',
      title: 'Plumbing',
      startingPrice: 199,
      imageAsset: 'assets/images/service_plumbing.png',
    ),
    ServiceModel(
      id: 'electrical',
      title: 'Electrical Work',
      startingPrice: 399,
      imageAsset: 'assets/images/service_electrical.png',
    ),
    ServiceModel(
      id: 'ac_repair',
      title: 'AC Repair',
      startingPrice: 399,
      imageAsset: 'assets/images/service_ac_repair.png',
    ),
    ServiceModel(
      id: 'cleaning',
      title: 'Cleaning',
      startingPrice: 399,
      imageAsset: 'assets/images/service_cleaning.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.black12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, size: 20, color: Colors.black87),
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    screenTitle,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            // Grid of service cards
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.69,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: double.infinity,
                            height: 116,
                            child: Image.asset(
                              service.imageAsset,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: const Color(0xFFE2E8F0),
                                child: const Icon(Icons.handyman_outlined, size: 40, color: Colors.black38),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          service.title,
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              service.pricePrefix,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '₹ ${service.startingPrice}',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          height: 38,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TaskersListScreen(
                                    serviceName: service.title,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              'Book Now',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
