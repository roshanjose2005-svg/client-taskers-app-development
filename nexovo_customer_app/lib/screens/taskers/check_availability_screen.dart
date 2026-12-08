import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/selected_location.dart';
import '../../models/service_models.dart';
import '../booking/book_service_screen.dart';

class AvailabilitySelection {
  const AvailabilitySelection({
    required this.dateLabel,
    required this.timeSlot,
    this.date,
  });

  final String dateLabel;
  final String timeSlot;
  final DateTime? date;
}

class CheckAvailabilityScreen extends StatefulWidget {
  const CheckAvailabilityScreen({
    super.key,
    required this.tasker,
    this.serviceName = 'Service',
    this.location,
  });

  final TaskerProfile tasker;
  final String serviceName;
  final SelectedLocation? location;

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color accentBlue = Color(0xFF2E6396);
  static const Color screenBg = Color(0xFFF8FAFD);

  static Future<AvailabilitySelection?> showAsSheet(
    BuildContext context, {
    required TaskerProfile tasker,
    String serviceName = 'Service',
  }) {
    return showModalBottomSheet<AvailabilitySelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: screenBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: CheckAvailabilityScreen(
          tasker: tasker,
          serviceName: serviceName,
        ),
      ),
    );
  }

  @override
  State<CheckAvailabilityScreen> createState() =>
      _CheckAvailabilityScreenState();
}

class _CheckAvailabilityScreenState extends State<CheckAvailabilityScreen> {
  static const List<String> _dayLabels = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _allSlots = [
    '9:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
  ];

  late DateTime _weekStart;
  late int _selectedDayIndex;
  String? _selectedSlot;

  @override
  void initState() {
    super.initState();
    // Match check availability.jpg initial state: 12 - 18 May 2024, Mon 13, 11:00 AM.
    _weekStart = DateTime(2024, 5, 12);
    _selectedDayIndex = 1;
    _selectedSlot = '11:00 AM';
  }

  List<DateTime> get _weekDates =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  String get _weekRangeLabel {
    final start = _weekDates.first;
    final end = _weekDates.last;
    if (start.month == end.month) {
      return '${start.day} - ${end.day} ${_monthNames[end.month - 1]} ${end.year}';
    }
    return '${start.day} ${_monthNames[start.month - 1]} - ${end.day} ${_monthNames[end.month - 1]} ${end.year}';
  }

  Set<String> _unavailableSlotsForDay(int dayIndex) {
    // Mon 13 matches check availability.jpg (12:00 PM, 01:00 PM, 04:00 PM unavailable).
    switch (dayIndex % 4) {
      case 1:
        return {'12:00 PM', '01:00 PM', '04:00 PM'};
      case 2:
        return {'9:00 AM', '02:00 PM'};
      case 3:
        return {'10:00 AM', '01:00 PM', '05:00 PM'};
      default:
        return {'11:00 AM', '03:00 PM'};
    }
  }

  void _shiftWeek(int deltaWeeks) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * deltaWeeks));
      final unavailable = _unavailableSlotsForDay(_selectedDayIndex);
      if (_selectedSlot == null || unavailable.contains(_selectedSlot)) {
        _selectedSlot = _allSlots.firstWhere(
          (slot) => !unavailable.contains(slot),
          orElse: () => _allSlots.first,
        );
      }
    });
  }

  void _selectDay(int index) {
    setState(() {
      _selectedDayIndex = index;
      final unavailable = _unavailableSlotsForDay(index);
      if (_selectedSlot == null || unavailable.contains(_selectedSlot)) {
        _selectedSlot = _allSlots.firstWhere(
          (slot) => !unavailable.contains(slot),
          orElse: () => _allSlots.first,
        );
      }
    });
  }

  void _confirmSlot() {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an available time slot')),
      );
      return;
    }

    final selectedDate = _weekDates[_selectedDayIndex];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookServiceScreen(
          tasker: widget.tasker,
          serviceName: widget.serviceName,
          location: widget.location,
          initialDate: selectedDate,
          initialTimeSlot: _selectedSlot,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekDates = _weekDates;
    final unavailableSlots = _unavailableSlotsForDay(_selectedDayIndex);

    return Scaffold(
      backgroundColor: CheckAvailabilityScreen.screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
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
                    'Check Availability',
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Select Date heading
                    Text(
                      'Select Date',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Week range selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _WeekArrowButton(
                          icon: Icons.chevron_left,
                          onTap: () => _shiftWeek(-1),
                        ),
                        InkWell(
                          onTap: () => _shiftWeek(1),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: CheckAvailabilityScreen.primaryBlue,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _weekRangeLabel,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: Color(0xFF1E293B),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _WeekArrowButton(
                          icon: Icons.chevron_right,
                          onTap: () => _shiftWeek(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 7-day Calendar Strip
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(7, (index) {
                          final date = weekDates[index];
                          final isSelected = index == _selectedDayIndex;
                          return GestureDetector(
                            onTap: () => _selectDay(index),
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              children: [
                                Text(
                                  _dayLabels[index],
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: 30,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? CheckAvailabilityScreen.primaryBlue
                                        : Colors.transparent,
                                  ),
                                  child: Text(
                                    '${date.day}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Time Slot Header + Legend
                    Row(
                      children: [
                        Text(
                          'Time Slot',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const Spacer(),
                        const _LegendDot(
                          fill: Color(0xFFCFFAEA),
                          border: Color(0xFF5EEAD4),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Available',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const _LegendDot(
                          fill: Color(0xFFFED7D7),
                          border: Color(0xFFFCA5A5),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Unavailable',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 3x3 Time Slots Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 14,
                        childAspectRatio: 2.35,
                      ),
                      itemCount: _allSlots.length,
                      itemBuilder: (context, index) {
                        final slot = _allSlots[index];
                        final isUnavailable = unavailableSlots.contains(slot);
                        final isSelected =
                            !isUnavailable && _selectedSlot == slot;

                        final Color bgColor;
                        final Color borderColor;
                        final Color textColor;

                        if (isSelected) {
                          bgColor = CheckAvailabilityScreen.primaryBlue;
                          borderColor = CheckAvailabilityScreen.primaryBlue;
                          textColor = Colors.white;
                        } else if (isUnavailable) {
                          bgColor = const Color(0xFFFED7D7);
                          borderColor = const Color(0xFFF87171);
                          textColor = const Color(0xFFEF4444);
                        } else {
                          bgColor = const Color(0xFFCCFBF1);
                          borderColor = const Color(0xFF34D399);
                          textColor = const Color(0xFF10B981);
                        }

                        return InkWell(
                          onTap: () {
                            if (isUnavailable) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$slot is not available'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                              return;
                            }
                            setState(() => _selectedSlot = slot);
                          },
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: borderColor,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              slot,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Book Now Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _confirmSlot,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CheckAvailabilityScreen.accentBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Book Now',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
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

class _WeekArrowButton extends StatelessWidget {
  const _WeekArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEDF2F7),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 20,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.fill,
    required this.border,
  });

  final Color fill;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: border, width: 1),
      ),
    );
  }
}
