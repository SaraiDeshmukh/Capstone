import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import '../../auth/provider/auth_provider.dart'; // Update path as needed

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    final TextEditingController confirmPasswordController =
        TextEditingController();

    return Scaffold(
      backgroundColor: const Color(0xFF8ACBCC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Create Your Account',
                style: GoogleFonts.leagueSpartan(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 40),
              _buildTextField(controller: nameController, hint: 'Your Name'),
              const SizedBox(height: 20),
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
              _buildTextField(
                controller: passwordController,
                hint: 'Password',
                obscure: true,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: confirmPasswordController,
                hint: 'Confirm Password',
                obscure: true,
              ),
              const SizedBox(height: 30),

              // Sign Up Button with FirebaseAuthProvider
              Consumer<FirebaseAuthProvider>(
                builder: (context, provider, _) {
                  return provider.loading
                      ? Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                        onPressed: () async {
                          if (passwordController.text !=
                              confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Passwords do not match'),
                              ),
                            );
                            return;
                          }

                          final result = await provider.signUp(
                            emailController.text.trim(),
                            passwordController.text.trim(),
                            nameController.text.trim(),
                          );

                          if (result) {
                            UserSession.studentName =
                                nameController.text.trim().isEmpty
                                    ? 'Learner'
                                    : nameController.text.trim();
                            UserSession.cefrLevel = 'A1'; // default level

                            Navigator.pushReplacementNamed(
                              context,
                              '/dashboard',
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sign Up failed. Try again.'),
                              ),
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
                          'Create Account',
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
                            UserSession.studentName =
                                res.user?.displayName ?? 'Learner';
                            UserSession.cefrLevel = 'A1'; // default level

                            Navigator.pushReplacementNamed(
                              context,
                              '/dashboard',
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Signed in as {account.displayName}',
                                ),
                              ),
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
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Back to Sign In
                },
                child: Text(
                  'Already have an account? Sign In',
                  style: GoogleFonts.lexend(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      style: GoogleFonts.lexend(fontSize: 16, color: Colors.black),
    );
  }
}
