import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexovo_customer_app/models/booking_draft.dart';
import 'package:nexovo_customer_app/models/selected_location.dart';
import 'package:nexovo_customer_app/models/service_models.dart';
import 'package:nexovo_customer_app/screens/booking/book_service_screen.dart';
import 'package:nexovo_customer_app/screens/checkout/checkout_screen.dart';
import 'package:nexovo_customer_app/screens/checkout/payment_methods_screen.dart';
import 'package:nexovo_customer_app/screens/home/categories_screen.dart';
import 'package:nexovo_customer_app/screens/home/home_screen.dart';
import 'package:nexovo_customer_app/screens/home/popular_services_screen.dart';
import 'package:nexovo_customer_app/screens/home/specialized_services_screen.dart';
import 'package:nexovo_customer_app/screens/services/category_services_screen.dart';
import 'package:nexovo_customer_app/screens/taskers/check_availability_screen.dart';
import 'package:nexovo_customer_app/screens/taskers/tasker_profile_screen.dart';
import 'package:nexovo_customer_app/screens/taskers/taskers_list_screen.dart';

void main() {
  const testLocation = SelectedLocation(
    latitude: 11.8745,
    longitude: 75.3704,
    title: 'Kannur, Kerala',
    address: 'Near Railway Station, Kannur',
  );

  testWidgets('HomeScreen renders location header, search, categories and services',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(location: testLocation),
      ),
    );

    // Verify location title from passed SelectedLocation
    expect(find.text('Kannur, Kerala'), findsOneWidget);

    // Verify search bar hint
    expect(find.text('Search for services'), findsOneWidget);

    // Verify section headers
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Popular Services'), findsOneWidget);
    expect(find.text('Recommended Services'), findsOneWidget);

    // Verify bottom nav labels
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Tapping Category on HomeScreen navigates to CategoryServicesScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(location: testLocation),
      ),
    );

    final vehicleFinder = find.text('Vehicle\nServices');
    await tester.ensureVisible(vehicleFinder);
    await tester.tap(vehicleFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CategoryServicesScreen), findsOneWidget);
    expect(find.text('Vehicle Services'), findsOneWidget);
    expect(find.text('Mechanic to Home'), findsOneWidget);
  });

  testWidgets('CategoryServicesScreen navigates to TaskersListScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final category = ServiceRepository.getCategoryById('cleaning');
    await tester.pumpWidget(
      MaterialApp(
        home: CategoryServicesScreen(category: category),
      ),
    );

    expect(find.text('Cleaning'), findsWidgets);
    expect(find.text('Spring Cleaning'), findsOneWidget);

    await tester.tap(find.text('Spring Cleaning'));
    await tester.pumpAndSettle();

    expect(find.byType(TaskersListScreen), findsOneWidget);
    expect(find.text('Select a Tasker'), findsOneWidget);
    expect(find.text('Arun Kumar'), findsOneWidget);
  });

  testWidgets('Tapping Specialized Services navigates to SpecializedServicesScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(location: testLocation),
      ),
    );

    final specializedFinder = find.text('Specialized\nServices');
    await tester.ensureVisible(specializedFinder);
    await tester.tap(specializedFinder);
    await tester.pumpAndSettle();

    expect(find.byType(SpecializedServicesScreen), findsOneWidget);
    expect(find.text('Coconut Tree Climber'), findsOneWidget);
  });

  testWidgets('CategoriesScreen displays categories and navigates to CategoryServicesScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: CategoriesScreen(),
      ),
    );

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Cleaning'), findsOneWidget);

    await tester.tap(find.text('Cleaning'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryServicesScreen), findsOneWidget);
  });

  testWidgets('PopularServicesScreen displays services list and Book Now navigates to Taskers',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: PopularServicesScreen(),
      ),
    );

    expect(find.text('Recommended Services'), findsOneWidget);
    expect(find.text('Gardening'), findsOneWidget);

    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    expect(find.byType(TaskersListScreen), findsOneWidget);
  });

  testWidgets('TaskersListScreen bookmark toggles correctly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: TaskersListScreen(serviceName: 'Cleaning'),
      ),
    );

    expect(find.text('Select a Tasker'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsWidgets);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
    await tester.pump();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('Tapping Tasker card opens TaskerProfileScreen with tabs & availability',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: TaskersListScreen(serviceName: 'Cleaning'),
      ),
    );

    await tester.tap(find.text('Arun Kumar'));
    await tester.pumpAndSettle();

    expect(find.byType(TaskerProfileScreen), findsOneWidget);
    expect(find.text('520+'), findsOneWidget);
    expect(find.text('6 Years'), findsOneWidget);
    expect(find.text('About'), findsWidgets);
    expect(find.text('Portfolio'), findsWidgets);
    expect(find.text('Reviews'), findsOneWidget);
    expect(find.text('Check Availability'), findsOneWidget);

    // Switch to Portfolio tab
    await tester.tap(find.text('Portfolio').first);
    await tester.pumpAndSettle();
    expect(find.text('4 Photos'), findsOneWidget);

    // Switch to Reviews tab
    await tester.tap(find.text('Reviews'));
    await tester.pumpAndSettle();
    expect(find.text('Customer Reviews'), findsOneWidget);
    expect(find.text('Sarah'), findsWidgets);

    // Open Check Availability screen
    await tester.tap(find.text('Check Availability'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckAvailabilityScreen), findsOneWidget);
    expect(find.text('Select Date'), findsOneWidget);
    expect(find.text('11:00 AM'), findsOneWidget);

    // Tap Book Now on CheckAvailabilityScreen -> launches BookServiceScreen
    await tester.tap(find.text('Book Now'));
    await tester.pumpAndSettle();
    expect(find.byType(BookServiceScreen), findsOneWidget);
    expect(find.text('Book Service'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('BookServiceScreen pre-fills location, steps to details and emits BookingDraft',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    BookingDraft? capturedDraft;
    final tasker = ServiceRepository.getTaskersForService('Cleaning').first;

    await tester.pumpWidget(
      MaterialApp(
        home: BookServiceScreen(
          tasker: tasker,
          serviceName: 'Cleaning',
          location: testLocation,
          onProceedToCheckout: (draft) => capturedDraft = draft,
        ),
      ),
    );

    // Step 1: Calendar and Time Slot
    expect(find.text('March'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('11:00 AM'), findsOneWidget);

    await tester.tap(find.text('02:00 PM'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: Service Address, Phone Number, Special Instructions, Add Photo
    expect(find.text('Service Address'), findsOneWidget);
    expect(find.text('Kannur, Kerala'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Add a Photo'), findsOneWidget);
    expect(find.text('Proceed to Checkout'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your phone number'),
      '9876543210',
    );
    await tester.enterText(
      find.widgetWithText(
          TextField, 'Add any special instructions for the tasker...'),
      'Please bring eco-friendly supplies',
    );

    await tester.tap(find.text('Proceed to Checkout'));
    await tester.pumpAndSettle();

    expect(capturedDraft, isNotNull);
    expect(capturedDraft!.serviceName, 'Cleaning');
    expect(capturedDraft!.tasker.name, 'Arun Kumar');
    expect(capturedDraft!.serviceAddress.title, 'Kannur, Kerala');
    expect(capturedDraft!.timeSlot, '02:00 PM');
    expect(capturedDraft!.phoneNumber, '9876543210');
    expect(capturedDraft!.notes, 'Please bring eco-friendly supplies');
    expect(capturedDraft!.estimatedTotal, 568);
  });

  testWidgets('BookServiceScreen navigates to CheckoutScreen and applies promo code',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final tasker = ServiceRepository.getTaskersForService('Cleaning').first;

    await tester.pumpWidget(
      MaterialApp(
        home: BookServiceScreen(
          tasker: tasker,
          serviceName: 'Cleaning',
          location: testLocation,
          initialStep: 1,
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your phone number'),
      '9876543210',
    );
    await tester.tap(find.text('Proceed to Checkout'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckoutScreen), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Service Summary'), findsOneWidget);
    expect(find.text('Price Details'), findsOneWidget);
    expect(find.text('Payment Method'), findsOneWidget);
    expect(find.text('₹ 568'), findsWidgets);

    // Apply promo code SAVE100
    await tester.tap(find.text('Use SAVE100'));
    await tester.pumpAndSettle();
    expect(find.text('- ₹ 100'), findsOneWidget);
    expect(find.text('₹ 468'), findsWidgets);
  });

  testWidgets('SavedUpiScreen and AddUpiScreen verification flow works',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SavedUpiScreen(),
      ),
    );

    expect(find.text('Saved UPI ID'), findsOneWidget);
    expect(find.text('johnmathew@okhdfcbank'), findsOneWidget);

    await tester.tap(find.text('Add UPI ID'));
    await tester.pumpAndSettle();
    expect(find.byType(AddUpiScreen), findsOneWidget);
    expect(find.text('Enter Your UPI ID'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your upi id'),
      'anita@okicici',
    );
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Verifying'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('UPI Connected Successfully'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('anita@okicici'), findsOneWidget);
  });

  testWidgets('SavedCardsScreen and AddCardScreen flow works',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SavedCardsScreen(),
      ),
    );

    expect(find.text('Saved Cards'), findsOneWidget);
    expect(find.text('HDFC Bank Visa'), findsOneWidget);

    await tester.tap(find.text('Add Card'));
    await tester.pumpAndSettle();
    expect(find.byType(AddCardScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your card holder name'),
      'Anita Nair',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your card number'),
      '4111222233339999',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'MM / YY'),
      '09/29',
    );
    await tester.enterText(
      find.widgetWithText(TextField, '***'),
      '123',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add Card'));
    await tester.pumpAndSettle();
    expect(find.text('Card Added Successfully'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('**** **** **** 9999'), findsOneWidget);
  });
}
