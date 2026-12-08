import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/booking_record.dart';
import '../booking/track_booking_screen.dart';
import '../chat/chat_screen.dart';
import '../reviews/rate_review_screen.dart';
import '../taskers/check_availability_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    this.onBrowseServices,
  });

  final VoidCallback? onBrowseServices;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color screenBg = Color(0xFFF8FAFD);

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _selectedTabIndex = 0; // 0: Active, 1: Scheduled, 2: Completed

  static const List<String> _tabs = ['Active', 'Scheduled', 'Completed'];

  void _openChat(BookingRecord booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          tasker: booking.draft.tasker,
          booking: booking,
        ),
      ),
    );
  }

  void _openTrackDetails(BookingRecord booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrackBookingScreen(booking: booking),
      ),
    );
  }

  void _openCheckAvailability(BookingRecord booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckAvailabilityScreen(
          tasker: booking.draft.tasker,
          serviceName: booking.draft.serviceName,
          location: booking.draft.serviceAddress,
        ),
      ),
    );
  }

  void _openRateAndReviewSheet(BookingRecord booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RateReviewScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: TasksScreen.screenBg,
      child: Column(
        children: [
          const SizedBox(height: 14),
          // Top Title
          Center(
            child: Text(
              'My Tasks',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Segmented Tab Bar (Active | Scheduled | Completed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFE6EDF5),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final selected = _selectedTabIndex == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: selected
                              ? TasksScreen.primaryBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _tabs[index],
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: selected
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Task List
          Expanded(
            child: ListenableBuilder(
              listenable: BookingStore.instance,
              builder: (context, _) {
                final store = BookingStore.instance;
                final List<BookingRecord> items;
                if (_selectedTabIndex == 0) {
                  items = store.activeBookings;
                } else if (_selectedTabIndex == 1) {
                  items = store.scheduledBookings;
                } else {
                  items = store.completedBookings;
                }

                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 84),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFE6EDF5),
                            ),
                            child: const Icon(
                              Icons.assignment_outlined,
                              size: 32,
                              color: TasksScreen.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No ${_tabs[_selectedTabIndex].toLowerCase()} tasks',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Book a trusted service professional to see your tasks here.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          if (widget.onBrowseServices != null) ...[
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: widget.onBrowseServices,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: TasksScreen.primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 11,
                                ),
                              ),
                              child: Text(
                                'Browse Services',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 102),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final booking = items[index];
                    return _TaskCard(
                      booking: booking,
                      isCompletedTab: _selectedTabIndex == 2,
                      onPrimaryLeftTap: _selectedTabIndex == 2
                          ? () => _openRateAndReviewSheet(booking)
                          : () => _openChat(booking),
                      onPrimaryRightTap: _selectedTabIndex == 2
                          ? () => _openCheckAvailability(booking)
                          : () => _openTrackDetails(booking),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.booking,
    required this.isCompletedTab,
    required this.onPrimaryLeftTap,
    required this.onPrimaryRightTap,
  });

  final BookingRecord booking;
  final bool isCompletedTab;
  final VoidCallback onPrimaryLeftTap;
  final VoidCallback onPrimaryRightTap;

  @override
  Widget build(BuildContext context) {
    final tasker = booking.draft.tasker;
    final isPending = booking.status == BookingStatus.pending;

    final Color badgeBg = isPending
        ? const Color(0xFFFEF3C7)
        : const Color(0xFFD1FAE5);
    final Color badgeText = isPending
        ? const Color(0xFFD97706)
        : const Color(0xFF10B981);

    final dateText =
        '${BookingStore.formatCommaDate(booking.draft.scheduledDate)}  ${booking.draft.timeSlot}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Tasker Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with verified badge
              SizedBox(
                width: 82,
                height: 82,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 78,
                        height: 78,
                        child: Image.asset(
                          tasker.avatarAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: const Color(0xFFE2E8F0),
                            child: const Icon(
                              Icons.person,
                              size: 34,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (tasker.isVerified)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.verified,
                            size: 18,
                            color: TasksScreen.primaryBlue,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Name, Role, Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tasker.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                tasker.role,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Clean Flutter status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            booking.statusLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: badgeText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          isCompletedTab
                              ? '₹ ${booking.amountPaid}'
                              : '₹ ${tasker.hourlyRate}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        if (!isCompletedTab) ...[
                          const SizedBox(width: 2),
                          Text(
                            '/hr',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Service ID and Booking Date & Time
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service ID',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      booking.serviceId,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Date & Time',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      dateText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Bottom Buttons Row
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: onPrimaryLeftTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: const Color(0xFF0F172A),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(
                      isCompletedTab ? 'Rate & Review' : 'Message',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: onPrimaryRightTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TasksScreen.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(
                      isCompletedTab ? 'Check Availability' : 'Track Details',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
