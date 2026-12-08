import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/account_store.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color screenBg = Color(0xFFF8FAFD);

  IconData _iconForType(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.offer:
        return Icons.local_offer_outlined;
      case AppNotificationType.confirmed:
        return Icons.check_circle_outline_rounded;
      case AppNotificationType.reminder:
        return Icons.notifications_none_rounded;
    }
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
                    'Notifications',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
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
                          Icons.settings_outlined,
                          size: 20,
                          color: Color(0xFF0F172A),
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const NotificationSettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Notifications Feed
            Expanded(
              child: ListenableBuilder(
                listenable: NotificationStore.instance,
                builder: (context, _) {
                  final items = NotificationStore.instance.items;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final unread = !item.isRead;
                      return InkWell(
                        onTap: () =>
                            NotificationStore.instance.markAsRead(item.id),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: unread
                                ? const Color(0xFFE6EDF5)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: unread
                                  ? const Color(0xFFCBD5E1)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: unread
                                      ? const Color(0xFFCBD5E1).withValues(
                                          alpha: 0.55,
                                        )
                                      : Colors.white,
                                  border: Border.all(
                                    color: unread
                                        ? Colors.transparent
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Icon(
                                  _iconForType(item.type),
                                  size: 20,
                                  color: unread
                                      ? primaryBlue
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: unread
                                            ? primaryBlue
                                            : const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.body,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        height: 1.4,
                                        color: unread
                                            ? primaryBlue.withValues(
                                                alpha: 0.85,
                                              )
                                            : const Color(0xFF334155),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      item.timeAgo,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: unread
                                            ? primaryBlue.withValues(
                                                alpha: 0.75,
                                              )
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  static const Color primaryBlue = Color(0xFF20569B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                    'Notifications Settings',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),

            // Toggle Switches List
            Expanded(
              child: ListenableBuilder(
                listenable: NotificationStore.instance,
                builder: (context, _) {
                  final store = NotificationStore.instance;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      _SettingToggleRow(
                        icon: Icons.notifications_none_rounded,
                        title: 'Push Notifications',
                        value: store.pushNotifications,
                        onChanged: (v) => store.setSetting('push', v),
                      ),
                      _SettingToggleRow(
                        icon: Icons.calendar_today_outlined,
                        title: 'Booking Updates',
                        value: store.bookingUpdates,
                        onChanged: (v) => store.setSetting('booking', v),
                      ),
                      _SettingToggleRow(
                        icon: Icons.local_offer_outlined,
                        title: 'Offers & Promotions',
                        value: store.offersPromotions,
                        onChanged: (v) => store.setSetting('offers', v),
                      ),
                      _SettingToggleRow(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Messages',
                        value: store.messages,
                        onChanged: (v) => store.setSetting('messages', v),
                      ),
                      _SettingToggleRow(
                        icon: Icons.access_time_rounded,
                        title: 'Task Reminders',
                        value: store.taskReminders,
                        onChanged: (v) => store.setSetting('reminders', v),
                      ),
                      _SettingToggleRow(
                        icon: Icons.build_outlined,
                        title: 'New Services',
                        value: store.newServices,
                        onChanged: (v) => store.setSetting('services', v),
                      ),
                    ],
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

class _SettingToggleRow extends StatelessWidget {
  const _SettingToggleRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE6EDF5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: NotificationSettingsScreen.primaryBlue,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: NotificationSettingsScreen.primaryBlue,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFCBD5E1),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}
