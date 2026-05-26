import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:first_app/shared/widgets/google_sign_in_btn.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_web/firebase_auth_web.dart';

// ─── Phone OTP Dialog ─────────────────────────────────────────────────────────

class PhoneOtpDialog extends StatefulWidget {
  const PhoneOtpDialog({super.key});
  @override
  State<PhoneOtpDialog> createState() => _PhoneOtpDialogState();
}

class _PhoneOtpDialogState extends State<PhoneOtpDialog> {
  final _phoneController = TextEditingController();
  final _otpController   = TextEditingController();
  dynamic _confirmationResult;
  bool _otpSent  = false;
  bool _loading  = false;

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
      final result = await FirebaseAuth.instance
          .signInWithPhoneNumber('+91${_phoneController.text.trim()}', verifier);
      setState(() { _confirmationResult = result; _otpSent = true; _loading = false; });
    } on FirebaseAuthException catch (e) {
      setState(() => _loading = false);
      String msg = 'Failed to send OTP';
      if (e.code == 'too-many-requests') msg = 'Service temporarily unavailable. Try again later.';
      else if (e.code == 'invalid-phone-number') msg = 'Invalid phone number format.';
      else msg = e.message ?? msg;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unexpected error: $e')));
    }
  }

  Future<void> verifyOtp() async {
    try {
      final cred = await _confirmationResult?.confirm(_otpController.text.trim());
      if (cred != null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTP verified. You are logged in!')));
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OTP verification failed: ${e.message ?? "Unknown error"}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text('Sign In with OTP', style: AppText.head(18)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        AppTextField(
            controller: _phoneController,
            hint: 'Phone (+CountryCode)',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone),
        if (_otpSent) ...[
          const SizedBox(height: 12),
          AppTextField(
              controller: _otpController,
              hint: 'Enter OTP',
              icon: Icons.lock_outline,
              keyboardType: TextInputType.number),
        ],
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: AppText.body(14, color: AppColors.inkSub))),
        AppPrimaryBtn(
          label: _otpSent ? 'Verify OTP' : 'Send OTP',
          onTap: _loading ? () {} : (_otpSent ? verifyOtp : sendOtp),
          loading: _loading,
          color: AppColors.purple,
        ),
      ],
    );
  }
}

// ─── Sign In Page ─────────────────────────────────────────────────────────────

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage>
    with SingleTickerProviderStateMixin {
  final _phoneCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 550))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: DotGridBackground(
        child: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(children: [

            // ── Warm cream header with ink border ────────────────────────────
            RfPageHeader(
              title: 'Welcome back!',
              subtitle: 'Sign in to continue your journey',
              backgroundColor: AppColors.pageBg,
              trailing: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.sun,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: AppShadows.pop,
                ),
                child: const Icon(Icons.menu_book_rounded,
                    size: 18, color: AppColors.ink),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Column(children: [
                const SizedBox(height: 24),

                // ── Form card — ink border + pop shadow ──────────────────────
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xl2),
                    border: Border.all(color: AppColors.ink, width: 2),
                    boxShadow: AppShadows.popLg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Phone Number'),
                      AppTextField(
                        controller: _phoneCtrl,
                        hint: 'Enter your phone number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(height: 18),
                      _fieldLabel('Password'),
                      AppTextField(
                        controller: _passwordCtrl,
                        hint: 'Enter your password',
                        icon: Icons.lock_outline_rounded,
                        obscure: _obscure,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20, color: AppColors.inkMuted,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      const SizedBox(height: 26),

                      // Sign In button
                      Consumer<FirebaseAuthProvider>(
                        builder: (context, provider, _) => AppPrimaryBtn(
                          label: 'Sign In',
                          icon: Icons.login_rounded,
                          loading: provider.loading,
                          color: AppColors.primary,
                          onTap: () async {
                            final ok = await provider.login(
                              _phoneCtrl.text.trim(),
                              _passwordCtrl.text.trim(),
                            );
                            if (ok && context.mounted) {
                              await context.read<UserSession>().init();
                              Navigator.pushReplacementNamed(context, '/dashboard');
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Divider ──────────────────────────────────────────────────
                Row(children: [
                  const Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('or', style: AppText.body(13, color: AppColors.inkMuted)),
                  ),
                  const Expanded(child: Divider(color: AppColors.border)),
                ]),

                const SizedBox(height: 20),

                // ── Google button ────────────────────────────────────────────
                Consumer<FirebaseAuthProvider>(
                  builder: (context, provider, _) => GoogleSignInBtn(
                    label: 'Continue with Google',
                    onTap: () async {
                      try {
                        await provider.signInWithGoogleRedirect();
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Sign in failed: $e')));
                        }
                      }
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // ── Footer ───────────────────────────────────────────────────
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text("Don't have an account? ",
                      style: AppText.body(14, color: AppColors.inkSub)),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/signup'),
                    child: Text('Sign Up',
                        style: AppText.head(14, color: AppColors.primary)),
                  ),
                ]),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text('← Back to Home',
                      style: AppText.body(13, color: AppColors.inkMuted)),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ]),
        ),
      ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: AppText.head(13, color: AppColors.inkSub,
            w: FontWeight.w600)),
  );
}
