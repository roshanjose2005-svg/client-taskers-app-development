import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/booking_record.dart';
import '../../models/service_models.dart';
import '../booking/book_service_screen.dart';
import '../taskers/tasker_profile_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    this.onExploreTaskers,
  });

  final VoidCallback? onExploreTaskers;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color screenBg = Color(0xFFF8FAFD);

  String _serviceNameForTasker(TaskerProfile tasker) {
    final role = tasker.role.replaceAll(' Expert', '').trim();
    return role.isEmpty ? 'Service' : role;
  }

  void _openTaskerProfile(BuildContext context, TaskerProfile tasker) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskerProfileScreen(
          tasker: tasker,
          serviceName: _serviceNameForTasker(tasker),
          onBookmarkChanged: (saved) {
            if (!saved) {
              SavedTaskersStore.instance.removeSaved(tasker.id);
            } else {
              SavedTaskersStore.instance.addSaved(tasker);
            }
          },
        ),
      ),
    );
  }

  void _openBookService(BuildContext context, TaskerProfile tasker) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookServiceScreen(
          tasker: tasker,
          serviceName: _serviceNameForTasker(tasker),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: screenBg,
      child: Column(
        children: [
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Saved Taskers',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ListenableBuilder(
              listenable: SavedTaskersStore.instance,
              builder: (context, _) {
                final taskers = SavedTaskersStore.instance.savedTaskers;

                if (taskers.isEmpty) {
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
                              Icons.favorite_border_rounded,
                              size: 32,
                              color: primaryBlue,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No saved taskers yet',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap the heart icon on any tasker card to save your favorite professionals here.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          if (onExploreTaskers != null) ...[
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: onExploreTaskers,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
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
                                'Explore Services',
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

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 102),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: taskers.length,
                  itemBuilder: (context, index) {
                    final tasker = taskers[index];
                    return _SavedTaskerCard(
                      tasker: tasker,
                      onTapCard: () => _openTaskerProfile(context, tasker),
                      onToggleSave: () {
                        SavedTaskersStore.instance.toggleSaved(tasker);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${tasker.name} removed from saved taskers',
                            ),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () =>
                                  SavedTaskersStore.instance.addSaved(tasker),
                            ),
                          ),
                        );
                      },
                      onBookNow: () => _openBookService(context, tasker),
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

class _SavedTaskerCard extends StatelessWidget {
  const _SavedTaskerCard({
    required this.tasker,
    required this.onTapCard,
    required this.onToggleSave,
    required this.onBookNow,
  });

  final TaskerProfile tasker;
  final VoidCallback onTapCard;
  final VoidCallback onToggleSave;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapCard,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tasker Avatar with Heart Button
            AspectRatio(
              aspectRatio: 1.05,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      tasker.avatarAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Icon(
                          Icons.person,
                          size: 40,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onToggleSave,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 17,
                          color: SavedScreen.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Name & Star Rating
            Row(
              children: [
                Flexible(
                  child: Text(
                    tasker.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.star_rounded,
                  size: 15,
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(width: 2),
                Text(
                  tasker.rating.toStringAsFixed(1),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),

            // Role
            Text(
              tasker.role,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),

            // Rate
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹ ${tasker.hourlyRate}',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  '/hr',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const Spacer(),

            // Book Now CTA
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton(
                onPressed: onBookNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SavedScreen.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  'Book Now',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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
