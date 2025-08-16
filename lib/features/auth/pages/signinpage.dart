import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_web/firebase_auth_web.dart';

class PhoneOtpDialog extends StatefulWidget {
  const PhoneOtpDialog({super.key});

  @override
  State<PhoneOtpDialog> createState() => _PhoneOtpDialogState();
}

class _PhoneOtpDialogState extends State<PhoneOtpDialog> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  dynamic
  _confirmationResult; // or ConfirmationResultPlatform? if you want to be strict
  bool _otpSent = false;
  bool _loading = false;

  Future<void> sendOtp() async {
    try {
      setState(() => _loading = true);
      final authWeb = FirebaseAuthWeb.instance;
      final verifier = RecaptchaVerifier(
        auth: authWeb,
        container: 'recaptcha-container',
        size: RecaptchaVerifierSize.compact,
        theme: RecaptchaVerifierTheme.light,
      );

      final result = await FirebaseAuth.instance.signInWithPhoneNumber(
        '+91${_phoneController.text.trim()}',
        verifier,
      );

      setState(() {
        _confirmationResult = result;
        _otpSent = true;
        _loading = false;
      });
    } on FirebaseAuthException catch (e) {
      setState(() => _loading = false);
      String message = 'Failed to send OTP';

      if (e.code == 'too-many-requests') {
        message = 'Service temporarily unavailable. Try again later.';
      } else if (e.code == 'invalid-phone-number') {
        message = 'Invalid phone number format.';
      } else {
        message = e.message ?? message;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unexpected error: $e')));
    }
  }

  Future<void> verifyOtp() async {
    try {
      final userCredential = await _confirmationResult?.confirm(
        _otpController.text.trim(),
      );

      if (userCredential != null) {
        Navigator.pop(context); // Close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP verified. You are logged in!')),
        );
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'OTP verification failed: ${e.message ?? "Unknown error"}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sign In with OTP'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number (with +CountryCode)',
            ),
          ),
          if (_otpSent)
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Enter OTP'),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _loading ? null : (_otpSent ? verifyOtp : sendOtp),
          child:
              _loading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : Text(_otpSent ? 'Verify OTP' : 'Send OTP'),
        ),
      ],
    );
  }
}

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();

    return Scaffold(
      backgroundColor: const Color(0xFF8ACBCC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Sign In to Start Your Journey',
                style: GoogleFonts.leagueSpartan(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 40),

              // Email TextField
              TextField(
                controller: emailController,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Enter your Phone',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: GoogleFonts.lexend(fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 20),

              // Password TextField
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Password',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: GoogleFonts.lexend(fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 10),

              // Forgot Password
              // Align(
              //   alignment: Alignment.centerRight,
              //   child: TextButton(
              //     onPressed: () {
              //       showDialog(
              //         context: context,
              //         builder: (context) {
              //           return const PhoneOtpDialog();
              //         },
              //       );
              //     },
              //     child: Text(
              //       'Forgot Password? Get Phone OTP',
              //       style: GoogleFonts.lexend(color: Colors.black),
              //     ),
              //   ),
              // ),
              const SizedBox(height: 20),

              // Sign In Button
              Consumer<FirebaseAuthProvider>(
                builder: (context, provider, _) {
                  return provider.loading
                      ? Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                        onPressed: () async {
                          final res = await provider.login(
                            emailController.text.trim(),
                            passwordController.text.trim(),
                          );

                          // data needs to be fetched from database

                          // Fake user setup — replace with real auth logic
                          UserSession.studentName =
                              'Sarai'; // or fetch from database
                          UserSession.cefrLevel =
                              'B1'; // default level for demo

                          if (res) {
                            Navigator.pushReplacementNamed(
                              context,
                              '/dashboard',
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 60,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'Sign In',
                          style: GoogleFonts.lexend(fontSize: 16),
                        ),
                      );
                },
              ),
              const SizedBox(height: 20),
              Consumer<FirebaseAuthProvider>(
                builder: (context, provider, _) {
                  return ElevatedButton.icon(
                    icon: Icon(Icons.login),
                    label: Text('Sign in with Google'),
                    onPressed: () async {
                      try {
                        final res =
                            await provider
                                .signInWithGoogleAndGetCalendarToken();
                        if (res != null) {
                          if (context.mounted) {
                            UserSession.cefrLevel = 'A1'; // default level
                            UserSession.studentName =
                                res.user?.displayName ?? 'Learner';
                            Navigator.pushReplacementNamed(
                              context,
                              '/dashboard',
                            );
                          }
                        }
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Sign in failed: $error')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 60,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Don't have an account? Sign Up
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/signup');
                },
                child: Text(
                  "Don't have an account? Sign Up",
                  style: GoogleFonts.lexend(color: Colors.black),
                ),
              ),

              // Back to Home
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'Back to Home',
                  style: GoogleFonts.lexend(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
