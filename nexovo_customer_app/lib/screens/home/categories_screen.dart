import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/service_models.dart';
import '../services/category_services_screen.dart';
import 'specialized_services_screen.dart';

class CategoryItemData {
  const CategoryItemData({
    required this.id,
    required this.title,
    required this.fallbackIcon,
    this.iconAsset,
  });

  final String id;
  final String title;
  final IconData fallbackIcon;
  final String? iconAsset;
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color screenBg = Color(0xFFF8FAFD);

  static const List<CategoryItemData> categories = [
    CategoryItemData(
      id: 'cleaning',
      title: 'Cleaning',
      fallbackIcon: Icons.cleaning_services_outlined,
      iconAsset: 'assets/icons/cat_cleaning.png',
    ),
    CategoryItemData(
      id: 'vehicle',
      title: 'Vehicle\nServices',
      fallbackIcon: Icons.directions_car_outlined,
      iconAsset: 'assets/icons/cat_vehicle.png',
    ),
    CategoryItemData(
      id: 'house',
      title: 'House\nImprovement',
      fallbackIcon: Icons.home_outlined,
      iconAsset: 'assets/icons/cat_house.png',
    ),
    CategoryItemData(
      id: 'moving',
      title: 'Moving &\nRemoval',
      fallbackIcon: Icons.local_shipping_outlined,
      iconAsset: 'assets/icons/cat_moving.png',
    ),
    CategoryItemData(
      id: 'appliance',
      title: 'Appliance\nRepair',
      fallbackIcon: Icons.local_laundry_service_outlined,
      iconAsset: 'assets/icons/cat_appliance.png',
    ),
    CategoryItemData(
      id: 'carpentry',
      title: 'Carpentry',
      fallbackIcon: Icons.carpenter_outlined,
      iconAsset: 'assets/icons/cat_carpentry.png',
    ),
    CategoryItemData(
      id: 'personal',
      title: 'Personal\nAssistance',
      fallbackIcon: Icons.person_outline_rounded,
      iconAsset: 'assets/icons/cat_personal.png',
    ),
    CategoryItemData(
      id: 'electrical',
      title: 'Electrical,\nPlumbing &\nPainting',
      fallbackIcon: Icons.bolt_outlined,
      iconAsset: 'assets/icons/cat_electrical.png',
    ),
    CategoryItemData(
      id: 'specialized',
      title: 'Specialized\nServices',
      fallbackIcon: Icons.badge_outlined,
      iconAsset: 'assets/icons/cat_specialized.png',
    ),
    CategoryItemData(
      id: 'outdoor',
      title: 'Outdoor\nMaintenance',
      fallbackIcon: Icons.terrain_outlined,
      iconAsset: 'assets/icons/cat_outdoor.png',
    ),
    CategoryItemData(
      id: 'installations',
      title: 'Installations',
      fallbackIcon: Icons.build_outlined,
      iconAsset: 'assets/icons/cat_installations.png',
    ),
  ];

  void _onCategoryTap(BuildContext context, CategoryItemData category) {
    if (category.id == 'specialized') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const SpecializedServicesScreen(),
        ),
      );
    } else {
      final catModel = ServiceRepository.getCategoryById(category.id);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategoryServicesScreen(category: catModel),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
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
                        icon: const Icon(Icons.arrow_back, size: 20, color: Colors.black87),
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Categories',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.88,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return InkWell(
                    onTap: () => _onCategoryTap(context, cat),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (cat.iconAsset != null)
                            SizedBox(
                              width: 36,
                              height: 36,
                              child: Image.asset(
                                cat.iconAsset!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Icon(
                                  cat.fallbackIcon,
                                  size: 34,
                                  color: primaryBlue,
                                ),
                              ),
                            )
                          else
                            Icon(
                              cat.fallbackIcon,
                              size: 34,
                              color: primaryBlue,
                            ),
                          const SizedBox(height: 10),
                          Text(
                            cat.title,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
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
