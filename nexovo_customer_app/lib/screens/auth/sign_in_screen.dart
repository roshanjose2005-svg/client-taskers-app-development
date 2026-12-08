import 'package:flutter/material.dart';
import 'otp_verification_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController =
      TextEditingController();

  bool rememberMe = true;

  static const Color primaryBlue = Color(0xFF37658F);
  static const Color backgroundColor = Color(0xFFF7F8FC);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _signIn() {
    final input = _emailController.text.trim();

    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your phone number or email'),
        ),
      );
      return;
    }

    final isEmail = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(input);

    final isPhone = RegExp(
      r'^[0-9]{10}$',
    ).hasMatch(input);

    if (!isEmail && !isPhone) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid phone number or email'),
        ),
      );
      return;
    }

    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => OtpVerificationScreen(
                destination: isEmail ? 'email address' : 'phone number',
             ),
        ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {

            final illustrationHeight =
                (constraints.maxHeight * 0.32)
                    .clamp(160.0, 300.0);

            return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,

              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // LANGUAGE SELECTOR

                    Padding(
                      padding: const EdgeInsets.only(
                        top: 12,
                        right: 22,
                      ),

                      child: Align(
                        alignment: Alignment.topRight,

                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.language,
                              size: 22,
                              color: Colors.black54,
                            ),

                            SizedBox(width: 10),

                            Text(
                              'EN',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 25,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // HEADING

                    const SizedBox(height: 25),

                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                      ),

                      child: Column(
                        children: [

                          Text(
                            'Welcome Back!',
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            'Sign In to continue to your account.',
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ILLUSTRATION

                    SizedBox(
                      height: illustrationHeight,
                      width: double.infinity,

                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 8,
                        ),

                        child: Image.asset(
                          'assets/images/sign_in_illustration.png',
                          fit: BoxFit.contain,

                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Icon(
                              Icons.image_not_supported_outlined,
                              size: 60,
                              color: Colors.black26,
                            );
                          },
                        ),
                      ),
                    ),

                    // SIGN IN FORM

                    Container(
                      width: double.infinity,

                      padding: const EdgeInsets.fromLTRB(
                        18,
                        25,
                        18,
                        20,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(25),
                        ),

                        border: Border.all(
                          color: Colors.black12,
                        ),
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          const Text(
                            'Phone Number / email',

                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF222222),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // INPUT FIELD

                          TextField(
                            controller: _emailController,

                            keyboardType:
                                TextInputType.emailAddress,

                            textInputAction:
                                TextInputAction.done,

                            onSubmitted: (_) => _signIn(),

                            decoration: InputDecoration(
                              hintText:
                                  'Enter mobile number or email',

                              hintStyle: const TextStyle(
                                fontSize: 15,
                                color: Colors.black38,
                              ),

                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 23,
                              ),

                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(14),

                                borderSide: const BorderSide(
                                  color: primaryBlue,
                                  width: 1.5,
                                ),
                              ),

                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(14),

                                borderSide: const BorderSide(
                                  color: primaryBlue,
                                  width: 1.5,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(14),

                                borderSide: const BorderSide(
                                  color: primaryBlue,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 55),

                          // REMEMBER ME

                          Row(
                            children: [

                              SizedBox(
                                width: 30,
                                height: 30,

                                child: Checkbox(
                                  value: rememberMe,

                                  activeColor: primaryBlue,

                                  onChanged: (value) {
                                    setState(() {
                                      rememberMe = value ?? false;
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(width: 12),

                              const Text(
                                'Remember me',

                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // SIGN IN BUTTON

                          SizedBox(
                            width: double.infinity,
                            height: 58,

                            child: ElevatedButton(
                              onPressed: _signIn,

                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,

                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(35),
                                ),
                              ),

                              child: const Text(
                                'Sign in',

                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 90),

                          // SIGN UP

                          Center(
                            child: GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Sign up screen coming next.',
                                    ),
                                  ),
                                );
                              },

                              child: RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                  ),

                                  children: [

                                    TextSpan(
                                      text:
                                          'Don’t have an account? ',
                                    ),

                                    TextSpan(
                                      text: 'Sign up',

                                      style: TextStyle(
                                        color: primaryBlue,
                                        fontWeight:
                                            FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}