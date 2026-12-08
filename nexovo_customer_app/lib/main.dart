import 'package:flutter/material.dart';
import 'screens/auth/sign_in_screen.dart';

void main() {
  runApp(const ServeasysApp());
}

class ServeasysApp extends StatelessWidget {
  const ServeasysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SERVEASYS',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFD),
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF20569B),
        ),
      ),
      home: const OnboardingScreen(),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const Color primaryBlue = Color(0xFF20569B);
  static const Color darkBlue = Color(0xFF103A70);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 75),

                        // Logo
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: primaryBlue,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.home_repair_service_rounded,
                            size: 65,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Application name
                        const Text(
                          'SERVEASYS',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Tagline
                        const Text(
                          'Your Service. Our Priority',
                          style: TextStyle(
                            fontSize: 13,
                            color: primaryBlue,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Main illustration
                        Expanded(
                          child: Image.asset(
                            'assets/images/serveasys_onboarding_illustration.png',
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Description
                        const Text(
                          'Quality services at your doorstep.\n'
                          'Trusted professionals, every time.',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Page indicators
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            4,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 7,
                              ),
                              width: index == 0 ? 13 : 12,
                              height: index == 0 ? 13 : 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: index == 0
                                    ? darkBlue
                                    : const Color(0xFFD9E5FA),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Get Started Button
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignInScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(35),
                              ),
                            ),
                            child: const Text(
                              'Get Started',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
