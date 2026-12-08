import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexovo_customer_app/main.dart';
import 'package:nexovo_customer_app/screens/auth/sign_in_screen.dart';

void main() {
  testWidgets('SERVEASYS app launches successfully with OnboardingScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ServeasysApp());

    // Verify that the MaterialApp is loaded.
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify the application title.
    final app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.title, 'SERVEASYS');

    // Verify that the onboarding screen is the initial screen.
    expect(app.home, isA<OnboardingScreen>());

    // Verify that Onboarding UI components are present.
    expect(find.text('SERVEASYS'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Tap 'Get Started' and verify navigation to SignInScreen.
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
