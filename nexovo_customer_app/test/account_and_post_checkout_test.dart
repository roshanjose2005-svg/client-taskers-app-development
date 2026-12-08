import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexovo_customer_app/models/booking_draft.dart';
import 'package:nexovo_customer_app/models/selected_location.dart';
import 'package:nexovo_customer_app/models/service_models.dart';
import 'package:nexovo_customer_app/screens/booking/booking_confirmed_screen.dart';
import 'package:nexovo_customer_app/screens/booking/cancel_booking_screen.dart';
import 'package:nexovo_customer_app/screens/booking/track_booking_screen.dart';
import 'package:nexovo_customer_app/screens/chat/chat_screen.dart';
import 'package:nexovo_customer_app/screens/checkout/checkout_screen.dart';
import 'package:nexovo_customer_app/screens/home/home_screen.dart';
import 'package:nexovo_customer_app/screens/notifications/notifications_screen.dart';
import 'package:nexovo_customer_app/screens/profile/about_us_screen.dart';
import 'package:nexovo_customer_app/screens/profile/add_address_screen.dart';
import 'package:nexovo_customer_app/screens/profile/help_support_screen.dart';
import 'package:nexovo_customer_app/screens/profile/invite_friends_screen.dart';
import 'package:nexovo_customer_app/screens/profile/personal_info_screen.dart';
import 'package:nexovo_customer_app/screens/profile/profile_screen.dart';
import 'package:nexovo_customer_app/screens/profile/saved_addresses_screen.dart';
import 'package:nexovo_customer_app/screens/reviews/rate_review_screen.dart';

void main() {
  const testLocation = SelectedLocation(
    latitude: 11.8745,
    longitude: 75.3704,
    title: 'Kannur, Kerala',
    address: 'Near Railway Station, Kannur',
  );

  testWidgets('HomeScreen bell icon opens NotificationsScreen and settings',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(location: testLocation),
      ),
    );

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Special Offer!'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationSettingsScreen), findsOneWidget);
    expect(find.text('Push Notifications'), findsOneWidget);
  });

  testWidgets('HomeScreen bottom nav switches to Tasks, Saved, and Profile tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(location: testLocation),
      ),
    );

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Taskers'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('John Mathew'), findsOneWidget);
    expect(find.text('ACCOUNT SETTINGS'), findsOneWidget);
    expect(find.text('SUPPORT & LEGAL'), findsOneWidget);
  });

  testWidgets('ProfileScreen navigates to PersonalInfo, SavedAddresses, HelpSupport, InviteFriends, AboutUs, and Reviews',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SafeArea(child: ProfileScreen())),
      ),
    );

    // Personal Info via edit icon
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(PersonalInfoScreen), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Saved Addresses -> Add Address
    await tester.tap(find.text('Saved Addresses'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedAddressesScreen), findsOneWidget);
    await tester.tap(find.text('Add Address'));
    await tester.pumpAndSettle();
    expect(find.byType(AddAddressScreen), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Reviews & Ratings
    await tester.tap(find.text('Reviews & Ratings'));
    await tester.pumpAndSettle();
    expect(find.byType(RateReviewScreen), findsOneWidget);
    expect(find.text('My Reviews'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Invite Friends
    await tester.tap(find.text('Invite Friends'));
    await tester.pumpAndSettle();
    expect(find.byType(InviteFriendsScreen), findsOneWidget);
    expect(find.text('SERVEASYS123'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Help & Support
    final helpFinder = find.text('Help & Support');
    await tester.ensureVisible(helpFinder);
    await tester.tap(helpFinder);
    await tester.pumpAndSettle();
    expect(find.byType(HelpSupportScreen), findsOneWidget);
    expect(find.text('How do I book a service?'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // About Us
    final aboutFinder = find.text('About Us');
    await tester.ensureVisible(aboutFinder);
    await tester.tap(aboutFinder);
    await tester.pumpAndSettle();
    expect(find.byType(AboutUsScreen), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms & Conditions'), findsOneWidget);
  });

  testWidgets('Checkout Pay Now opens BookingConfirmed -> TrackBooking -> Chat & CancelBooking',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final tasker = ServiceRepository.getTaskersForService('Cleaning').first;
    final draft = BookingDraft(
      serviceName: 'Cleaning',
      categoryTitle: 'Cleaning',
      tasker: tasker,
      serviceAddress: testLocation,
      scheduledDate: DateTime(2026, 7, 20),
      timeSlot: '11:00 AM',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CheckoutScreen(draft: draft),
      ),
    );

    await tester.tap(find.text('Pay Now'));
    await tester.pumpAndSettle();

    expect(find.byType(BookingConfirmedScreen), findsOneWidget);
    expect(find.text('Your Booking is Confirmed'), findsOneWidget);

    await tester.tap(find.text('Track Booking'));
    await tester.pumpAndSettle();
    expect(find.byType(TrackBookingScreen), findsOneWidget);
    expect(find.text('On the Way'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel Booking'));
    await tester.pumpAndSettle();
    expect(find.byType(CancelBookingScreen), findsOneWidget);
    expect(find.text('Reason for Cancellation'), findsOneWidget);
  });

  testWidgets('TasksScreen Completed tab navigates to RateReviewScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(location: testLocation, initialNavIndex: 1),
      ),
    );

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rate & Review').first);
    await tester.pumpAndSettle();

    expect(find.byType(RateReviewScreen), findsOneWidget);
    expect(find.text('Tap a star to rate'), findsOneWidget);
    await tester.tap(find.text('Submit Review'));
    await tester.pumpAndSettle();

    expect(find.text('Thank You'), findsOneWidget);
  });
}
