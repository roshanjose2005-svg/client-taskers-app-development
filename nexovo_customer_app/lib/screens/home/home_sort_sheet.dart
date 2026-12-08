import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeSortSheet extends StatefulWidget {
  const HomeSortSheet({
    super.key,
    required this.selectedOption,
    required this.onOptionSelected,
  });

  final String selectedOption;
  final ValueChanged<String> onOptionSelected;

  static const Color primaryBlue = Color(0xFF2E6396);

  static Future<void> show(
    BuildContext context, {
    required String currentSort,
    required ValueChanged<String> onSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => HomeSortSheet(
        selectedOption: currentSort,
        onOptionSelected: onSelected,
      ),
    );
  }

  @override
  State<HomeSortSheet> createState() => _HomeSortSheetState();
}

class _HomeSortSheetState extends State<HomeSortSheet> {
  late String _currentSelection;

  static const List<String> sortOptions = [
    'Recommended',
    'Price(Lowest)',
    'Price(Highest)',
    'Positive Reviews(Highest)',
    'Total Reviews(Highest)',
    'Completed(Highest)',
  ];

  @override
  void initState() {
    super.initState();
    _currentSelection = widget.selectedOption;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 50,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 18),

            // Title
            Text(
              'Sort By',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 14),

            // Option list
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortOptions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final option = sortOptions[index];
                  final isSelected = option == _currentSelection;
                  return InkWell(
                    onTap: () {
                      setState(() => _currentSelection = option);
                      widget.onOptionSelected(option);
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check,
                              color: HomeSortSheet.primaryBlue,
                              size: 22,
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
