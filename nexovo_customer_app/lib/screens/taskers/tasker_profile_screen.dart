import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/selected_location.dart';
import '../../models/service_models.dart';
import '../booking/book_service_screen.dart';
import 'check_availability_screen.dart';

enum TaskerProfileTab { about, portfolio, reviews }

class TaskerProfileScreen extends StatefulWidget {
  const TaskerProfileScreen({
    super.key,
    required this.tasker,
    this.serviceName = 'Service',
    this.location,
    this.onBookmarkChanged,
    this.initialTab = TaskerProfileTab.about,
  });

  final TaskerProfile tasker;
  final String serviceName;
  final SelectedLocation? location;
  final ValueChanged<bool>? onBookmarkChanged;
  final TaskerProfileTab initialTab;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color accentBlue = Color(0xFF2E6396);
  static const Color starAmber = Color(0xFFF59E0B);

  @override
  State<TaskerProfileScreen> createState() => _TaskerProfileScreenState();
}

class _TaskerProfileScreenState extends State<TaskerProfileScreen> {
  late bool _isSaved;
  late TaskerProfileTab _activeTab;
  bool _isBioExpanded = false;
  AvailabilitySelection? _selectedAvailability;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.tasker.isSaved;
    _activeTab = widget.initialTab;
  }

  void _toggleSave() {
    setState(() => _isSaved = !_isSaved);
    widget.tasker.isSaved = _isSaved;
    widget.onBookmarkChanged?.call(_isSaved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSaved ? 'Saved to favorites' : 'Removed from favorites',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openCheckAvailability() async {
    final result = await Navigator.push<AvailabilitySelection>(
      context,
      MaterialPageRoute(
        builder: (context) => CheckAvailabilityScreen(
          tasker: widget.tasker,
          serviceName: widget.serviceName,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() => _selectedAvailability = result);
    }
  }

  Future<void> _onBookNow() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookServiceScreen(
          tasker: widget.tasker,
          serviceName: widget.serviceName,
          location: widget.location,
          initialDate: _selectedAvailability?.date,
          initialTimeSlot: _selectedAvailability?.timeSlot,
        ),
      ),
    );
  }

  void _showPortfolioPreview(String assetPath) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                radius: 18,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 18, color: Colors.black87),
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tasker;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hero Photo + Overlaid Controls & Stat Pills
                Stack(
                  children: [
                    SizedBox(
                      height: 360,
                      width: double.infinity,
                      child: Image.asset(
                        t.avatarAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: const Color(0xFFCBD5E1),
                          child: const Icon(
                            Icons.person,
                            size: 80,
                            color: Colors.black26,
                          ),
                        ),
                      ),
                    ),

                    // Top Navigation Icons
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CircleIconButton(
                              icon: Icons.arrow_back,
                              onTap: () => Navigator.pop(context),
                            ),
                            _CircleIconButton(
                              icon: _isSaved
                                  ? Icons.favorite
                                  : Icons.favorite_border_rounded,
                              iconColor: _isSaved ? Colors.red : Colors.black87,
                              onTap: _toggleSave,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Frosted Stat Pills
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 22,
                      child: Row(
                        children: [
                          Expanded(
                            child: _HeroStatPill(
                              icon: Icons.description_outlined,
                              value: '${t.jobsCompleted}+',
                              label: 'Jobs Completed',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HeroStatPill(
                              icon: Icons.work_outline_rounded,
                              value: '${t.experienceYears} Years',
                              label: 'Experience',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // 2. White Profile Sheet
                Transform.translate(
                  offset: const Offset(0, -14),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name + Verified Badge + Rating
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                t.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            if (t.isVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified,
                                color: TaskerProfileScreen.primaryBlue,
                                size: 20,
                              ),
                            ],
                            const Spacer(),
                            GestureDetector(
                              onTap: () => setState(
                                () => _activeTab = TaskerProfileTab.reviews,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: TaskerProfileScreen.starAmber,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${t.rating.toStringAsFixed(1)} (${t.reviewCount} Reviews)',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        // Role
                        Text(
                          t.role,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Location
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: Color(0xFF475569),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              t.location,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: const Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),

                        // Selected availability badge if picked
                        if (_selectedAvailability != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF3FA),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: TaskerProfileScreen.primaryBlue
                                    .withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.event_available_outlined,
                                  size: 16,
                                  color: TaskerProfileScreen.primaryBlue,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Selected: ${_selectedAvailability!.dateLabel} • ${_selectedAvailability!.timeSlot}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: TaskerProfileScreen.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 18),

                        // 3. Tab Switcher (About / Portfolio / Reviews)
                        _buildTabSwitcher(),
                        const SizedBox(height: 20),

                        // 4. Tab Content
                        if (_activeTab == TaskerProfileTab.about)
                          _buildAboutTab(t)
                        else if (_activeTab == TaskerProfileTab.portfolio)
                          _buildPortfolioTab(t)
                        else
                          _buildReviewsTab(t),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 5. Sticky Bottom CTA Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '₹ ${t.hourlyRate}',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              ' /hr',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: _openCheckAvailability,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: TaskerProfileScreen.primaryBlue,
                              width: 1.3,
                            ),
                            foregroundColor: TaskerProfileScreen.primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            'Check Availability',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _onBookNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: TaskerProfileScreen.accentBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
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
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _buildTabPill(TaskerProfileTab.about, 'About'),
          _buildTabPill(TaskerProfileTab.portfolio, 'Portfolio'),
          _buildTabPill(TaskerProfileTab.reviews, 'Reviews'),
        ],
      ),
    );
  }

  Widget _buildTabPill(TaskerProfileTab tab, String label) {
    final isSelected = _activeTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = tab),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? TaskerProfileScreen.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAboutTab(TaskerProfile t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t.about,
          maxLines: _isBioExpanded ? null : 3,
          overflow:
              _isBioExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 13,
            height: 1.55,
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => setState(() => _isBioExpanded = !_isBioExpanded),
          child: Text(
            _isBioExpanded ? 'Read Less' : 'Read More',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: TaskerProfileScreen.primaryBlue,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Portfolio Preview
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Portfolio',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  setState(() => _activeTab = TaskerProfileTab.portfolio),
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: TaskerProfileScreen.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: t.portfolioAssets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final asset = t.portfolioAssets[index];
              return GestureDetector(
                onTap: () => _showPortfolioPreview(asset),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 82,
                    height: 76,
                    child: Image.asset(
                      asset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Icon(Icons.image_outlined),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // Customer Reviews Preview
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer Reviews',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  setState(() => _activeTab = TaskerProfileTab.reviews),
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: TaskerProfileScreen.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildReviewsGrid(t.reviews.take(2).toList()),
      ],
    );
  }

  Widget _buildPortfolioTab(TaskerProfile t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Portfolio',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            Text(
              '${t.portfolioAssets.length} Photos',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: t.portfolioAssets.length,
          itemBuilder: (context, index) {
            final asset = t.portfolioAssets[index];
            return GestureDetector(
              onTap: () => _showPortfolioPreview(asset),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFFE2E8F0),
                    child: const Icon(
                      Icons.image_outlined,
                      color: Colors.black26,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewsTab(TaskerProfile t) {
    final total = t.ratingBreakdown.values.fold<int>(0, (a, b) => a + b);
    final safeTotal = total == 0 ? 1 : total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rating Breakdown Summary Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFD),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    t.rating.toStringAsFixed(1),
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      5,
                      (_) => const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: TaskerProfileScreen.starAmber,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${t.reviewCount} Reviews',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: [5, 4, 3, 2, 1].map((star) {
                    final count = t.ratingBreakdown[star] ?? 0;
                    final fraction = count / safeTotal;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Text(
                            '$star',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: TaskerProfileScreen.starAmber,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: fraction,
                                minHeight: 6,
                                backgroundColor: const Color(0xFFE2E8F0),
                                color: TaskerProfileScreen.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        Text(
          'Customer Reviews',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        _buildReviewsGrid(t.reviews),
      ],
    );
  }

  Widget _buildReviewsGrid(List<TaskerReview> reviews) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.38,
      ),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Image.asset(
                        review.avatarAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: const Color(0xFFE2E8F0),
                          child: const Icon(Icons.person, size: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.reviewerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            5,
                            (_) => const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: TaskerProfileScreen.starAmber,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  review.comment,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    height: 1.35,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.black87,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 20, color: iconColor),
        padding: EdgeInsets.zero,
        onPressed: onTap,
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  const _HeroStatPill({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(29),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Icon(
              icon,
              size: 20,
              color: TaskerProfileScreen.primaryBlue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.85),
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
