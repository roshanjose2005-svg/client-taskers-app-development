import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'location_permission_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String destination;

  const OtpVerificationScreen({
    super.key,
    required this.destination,
  });

  @override
  State<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends State<OtpVerificationScreen> {

  static const Color primaryBlue = Color(0xFF37658F);

  final List<TextEditingController> controllers =
      List.generate(4, (_) => TextEditingController());

  final List<FocusNode> focusNodes =
      List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }

    for (final node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _verifyOtp() {
    final otp = controllers.map((e) => e.text).join();

    if (otp.length != 4) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter the complete OTP'),
        ),
        );
    return;
    }

    // Temporary OTP verification (API integration later).

    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => const LocationPermissionScreen(),
        ),
    );
    }
  Widget _otpBox(int index) {
    return SizedBox(
      width: 65,
      height: 48,

      child: TextField(
        controller: controllers[index],
        focusNode: focusNodes[index],

        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,

        maxLength: 1,

        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],

        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),

        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.black26,
            ),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.black26,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: primaryBlue,
              width: 1.5,
            ),
          ),
        ),

        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context)
                .requestFocus(focusNodes[index + 1]);
          }

          if (value.isEmpty && index > 0) {
            FocusScope.of(context)
                .requestFocus(focusNodes[index - 1]);
          }

          if (index == 3 && value.isNotEmpty) {
            FocusScope.of(context).unfocus();
          }

          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const SizedBox(height: 15),

                // BACK BUTTON

                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(
                    Icons.arrow_back,
                    size: 25,
                  ),
                ),

                const SizedBox(height: 25),

                // HEADING

                const Text(
                  'OTP Verification',

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 12),

                // DESCRIPTION

                Text(
                  'Enter the verification code we just sent on your ${widget.destination}',

                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 45),

                // OTP INPUT BOXES

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,

                  children: List.generate(
                    4,
                    (index) => _otpBox(index),
                  ),
                ),

                const SizedBox(height: 22),

                // RESEND OTP

                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [

                      const Text(
                        'Didn’t get the code? ',
                        style: TextStyle(
                          fontSize: 13,
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'OTP resend integration coming next.',
                              ),
                            ),
                          );
                        },

                        child: const Text(
                          'Resend',

                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 45),

                // VERIFY BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(
                    onPressed: _verifyOtp,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                    ),

                    child: const Text(
                      'Verify',

                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}