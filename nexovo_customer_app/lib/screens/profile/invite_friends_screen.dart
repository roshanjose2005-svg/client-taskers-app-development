import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class InviteFriendsScreen extends StatelessWidget {
  const InviteFriendsScreen({super.key});

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color screenBg = Color(0xFFF8FAFD);
  static const String referralCode = 'SERVEASYS123';

  void _copyCode(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: referralCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral code SERVEASYS123 copied!')),
    );
  }

  void _shareVia(BuildContext context, String channel) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Ready to share referral code $referralCode via $channel',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: screenBg,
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
                    'Invite Friends',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hero Referral Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 150,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F6FD),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  top: 18,
                                  left: 34,
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: const Color(0xFFDBEAFE),
                                    child: Icon(
                                      Icons.campaign_rounded,
                                      size: 20,
                                      color: primaryBlue,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 18,
                                  right: 34,
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: const Color(0xFFD1FAE5),
                                    child: const Icon(
                                      Icons.person_add_alt_1_rounded,
                                      size: 20,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: primaryBlue,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Icon(
                                        Icons.card_giftcard_rounded,
                                        size: 40,
                                        color: Color(0xFFFCD34D),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Earn ₹100 per referral',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: primaryBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Invite Friends & Earn Money',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Invite your friends and earn exciting rewards\nwhen they join!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              height: 1.45,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 2. Referral Code Section
                    Text(
                      'Your Referral Code',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              referralCode,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: primaryBlue,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _copyCode(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.copy_rounded,
                                    size: 19,
                                    color: primaryBlue,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Copy',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 3. Share Via Section
                    Text(
                      'Share via',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _ShareChannel(
                            label: 'Whatsapp',
                            bgColor: const Color(0xFF22C55E),
                            icon: Icons.chat_rounded,
                            iconColor: Colors.white,
                            onTap: () => _shareVia(context, 'Whatsapp'),
                          ),
                          _ShareChannel(
                            label: 'Facebook',
                            bgColor: const Color(0xFF1877F2),
                            icon: Icons.facebook_rounded,
                            iconColor: Colors.white,
                            onTap: () => _shareVia(context, 'Facebook'),
                          ),
                          _ShareChannel(
                            label: 'Instagram',
                            bgColor: const Color(0xFFE1306C),
                            icon: Icons.camera_alt_rounded,
                            iconColor: Colors.white,
                            onTap: () => _shareVia(context, 'Instagram'),
                          ),
                          _ShareChannel(
                            label: 'Other',
                            bgColor: Colors.white,
                            borderColor: const Color(0xFFCBD5E1),
                            icon: Icons.more_horiz_rounded,
                            iconColor: const Color(0xFF0F172A),
                            onTap: () => _shareVia(context, 'Other Apps'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareChannel extends StatelessWidget {
  const _ShareChannel({
    required this.label,
    required this.bgColor,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.borderColor,
  });

  final String label;
  final Color bgColor;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bgColor,
                border: borderColor != null
                    ? Border.all(color: borderColor!, width: 1.2)
                    : null,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
