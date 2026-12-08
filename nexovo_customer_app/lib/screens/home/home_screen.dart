import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/selected_location.dart';
import '../../models/service_models.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../saved/saved_screen.dart';
import '../services/category_services_screen.dart';
import '../taskers/taskers_list_screen.dart';
import '../tasks/tasks_screen.dart';
import 'categories_screen.dart';
import 'home_sort_sheet.dart';
import 'popular_services_screen.dart';
import 'specialized_services_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.location,
    this.initialNavIndex = 0,
  });

  final SelectedLocation location;
  final int initialNavIndex;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color darkBlue = Color(0xFF103A70);
  static const Color accentBlue = Color(0xFF2E6396);
  static const Color screenBg = Color(0xFFF8FAFD);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentNavIndex;
  String _activeSort = 'Recommended';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentNavIndex = widget.initialNavIndex.clamp(0, 3);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSortSheet() {
    HomeSortSheet.show(
      context,
      currentSort: _activeSort,
      onSelected: (newSort) {
        setState(() => _activeSort = newSort);
      },
    );
  }

  void _navigateToCategories() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CategoriesScreen()),
    );
  }

  void _navigateToPopularServices([String title = 'Popular Services']) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PopularServicesScreen(screenTitle: title),
      ),
    );
  }

  void _onCategoryItemTap(String id) {
    if (id == 'specialized') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const SpecializedServicesScreen(),
        ),
      );
    } else {
      final category = ServiceRepository.getCategoryById(id);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategoryServicesScreen(category: category),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationTitle = widget.location.title.isNotEmpty
        ? widget.location.title
        : 'Kochi, Kerala';

    return Scaffold(
      backgroundColor: HomeScreen.screenBg,
      body: SafeArea(
        child: Stack(
          children: [
            // Active Bottom Nav Tab Content
            Positioned.fill(
              child: _buildActiveTab(locationTitle),
            ),

            // 7. Floating Bottom Navigation Bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: _buildBottomNavBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTab(String locationTitle) {
    switch (_currentNavIndex) {
      case 1:
        return TasksScreen(
          onBrowseServices: () => setState(() => _currentNavIndex = 0),
        );
      case 2:
        return SavedScreen(
          onExploreTaskers: () => setState(() => _currentNavIndex = 0),
        );
      case 3:
        return ProfileScreen(locationLabel: locationTitle);
      case 0:
      default:
        return _buildHomeContent(locationTitle);
    }
  }

  Widget _buildHomeContent(String locationTitle) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

                  // 1. Top Location Header Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 22,
                          color: Color(0xFF0F172A),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    locationTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: Color(0xFF0F172A),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              size: 20,
                              color: Color(0xFF0F172A),
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const NotificationsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.search,
                            size: 22,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                color: const Color(0xFF0F172A),
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'Search for services',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  color: const Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: Color(0xFF64748B),
                            ),
                            onPressed: _openSortSheet,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Hero Promotional Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 374 / 180,
                        child: Image.asset(
                          'assets/images/home_banner.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: HomeScreen.accentBlue,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Reliable Help,\nAnytime You Need',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: HomeScreen.accentBlue,
                                  ),
                                  child: const Text('Book Now'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Page Indicator dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 30,
                        height: 5,
                        decoration: BoxDecoration(
                          color: HomeScreen.accentBlue,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCBD5E1),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 4. Categories Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Categories',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        TextButton(
                          onPressed: _navigateToCategories,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View all',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: HomeScreen.accentBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Categories Grid (2 rows x 4 columns)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.82,
                      children: [
                        _buildCategoryCard(
                          id: 'vehicle',
                          title: 'Vehicle\nServices',
                          iconAsset: 'assets/icons/home_vehicle.png',
                          fallbackIcon: Icons.build_outlined,
                        ),
                        _buildCategoryCard(
                          id: 'appliance',
                          title: 'Appliance\nRepair',
                          iconAsset: 'assets/icons/cat_appliance.png',
                          fallbackIcon: Icons.local_laundry_service_outlined,
                        ),
                        _buildCategoryCard(
                          id: 'moving',
                          title: 'Moving &\nRemoval',
                          iconAsset: 'assets/icons/cat_moving.png',
                          fallbackIcon: Icons.local_shipping_outlined,
                        ),
                        _buildCategoryCard(
                          id: 'personal',
                          title: 'Personal\nAssistance',
                          iconAsset: 'assets/icons/cat_personal.png',
                          fallbackIcon: Icons.person_outline_rounded,
                        ),
                        _buildCategoryCard(
                          id: 'electrical',
                          title: 'Electrical &\nPlumbing',
                          iconAsset: 'assets/icons/cat_electrical.png',
                          fallbackIcon: Icons.bolt_outlined,
                        ),
                        _buildCategoryCard(
                          id: 'specialized',
                          title: 'Specialized\nServices',
                          iconAsset: 'assets/icons/cat_specialized.png',
                          fallbackIcon: Icons.badge_outlined,
                        ),
                        _buildCategoryCard(
                          id: 'house',
                          title: 'House\nImprovement',
                          iconAsset: 'assets/icons/cat_house.png',
                          fallbackIcon: Icons.home_outlined,
                        ),
                        _buildCategoryCard(
                          id: 'carpentry',
                          title: 'Carpentry',
                          iconAsset: 'assets/icons/cat_carpentry.png',
                          fallbackIcon: Icons.carpenter_outlined,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 5. Popular Services Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Popular Services',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _navigateToPopularServices('Popular Services'),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View all',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: HomeScreen.accentBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 220,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildServiceCard(
                          title: 'Gardening',
                          price: 399,
                          imageAsset: 'assets/images/service_gardening.png',
                        ),
                        const SizedBox(width: 14),
                        _buildServiceCard(
                          title: 'Carpentry',
                          price: 299,
                          imageAsset: 'assets/images/service_carpentry.png',
                        ),
                        const SizedBox(width: 14),
                        _buildServiceCard(
                          title: 'Plumbing',
                          price: 199,
                          imageAsset: 'assets/images/service_plumbing.png',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 6. Recommended Services Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recommended Services',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _navigateToPopularServices('Recommended Services'),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View all',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: HomeScreen.accentBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 200,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildRecommendedCard(
                          title: 'Tv Repair',
                          price: 300,
                          imageAsset: 'assets/images/service_tv_repair.png',
                        ),
                        const SizedBox(width: 14),
                        _buildRecommendedCard(
                          title: 'Cleaning',
                          price: 200,
                          imageAsset: 'assets/images/service_cleaning_home.png',
                        ),
                        const SizedBox(width: 14),
                        _buildRecommendedCard(
                          title: 'Wall Repair',
                          price: 400,
                          imageAsset: 'assets/images/service_wall_repair.png',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
  }

  Widget _buildCategoryCard({
    required String id,
    required String title,
    required String iconAsset,
    required IconData fallbackIcon,
  }) {
    return InkWell(
      onTap: () => _onCategoryItemTap(id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Image.asset(
                iconAsset,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  fallbackIcon,
                  size: 26,
                  color: HomeScreen.accentBlue,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                height: 1.15,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard({
    required String title,
    required int price,
    required String imageAsset,
  }) {
    return Container(
      width: 156,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: double.infinity,
              height: 94,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: const Color(0xFFE2E8F0),
                  child: const Icon(Icons.handyman_outlined, color: Colors.black26),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Starting ₹ $price',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskersListScreen(serviceName: title),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: HomeScreen.accentBlue, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                'Book Now',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: HomeScreen.accentBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedCard({
    required String title,
    required int price,
    required String imageAsset,
  }) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: double.infinity,
              height: 78,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: const Color(0xFFE2E8F0),
                  child: const Icon(Icons.handyman_outlined, color: Colors.black26),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Starting ₹ $price',
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 30,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskersListScreen(serviceName: title),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: HomeScreen.accentBlue, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                'Book Now',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: HomeScreen.accentBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x150F172A),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
          _buildNavItem(1, Icons.assignment_outlined, Icons.assignment_rounded, 'Tasks'),
          _buildNavItem(2, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
          _buildNavItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _currentNavIndex == index;
    return InkWell(
      onTap: () {
        setState(() => _currentNavIndex = index);
      },
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected)
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: HomeScreen.accentBlue,
                ),
                child: Icon(
                  filledIcon,
                  size: 19,
                  color: Colors.white,
                ),
              )
            else
              Icon(
                outlineIcon,
                size: 24,
                color: const Color(0xFF1E293B),
              ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? HomeScreen.accentBlue : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
