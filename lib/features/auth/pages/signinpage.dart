import 'package:first_app/core/theme/ds.dart';
import 'package:first_app/features/auth/provider/auth_provider.dart';
import 'package:first_app/shared/widgets/google_sign_in_btn.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_web/firebase_auth_web.dart';

// ─── Phone OTP Dialog (logic unchanged, styled) ───────────────────────────────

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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP verified. You are logged in!')));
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text('Sign In with OTP', style: AppText.head(18)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        AppTextField(controller: _phoneController, hint: 'Phone (+CountryCode)', icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone),
        if (_otpSent) ...[
          const SizedBox(height: 12),
          AppTextField(controller: _otpController, hint: 'Enter OTP', icon: Icons.lock_outline,
              keyboardType: TextInputType.number),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppText.body(14, color: AppColors.inkSub))),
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
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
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
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const SizedBox(height: 32),

              // ── Header ─────────────────────────────────────────────────────
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.purple, AppColors.purpleDark],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: AppShadows.glow(AppColors.purple),
                ),
                child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 20),
              Text('Welcome back!', style: AppText.head(28)),
              const SizedBox(height: 6),
              Text('Sign in to continue your journey', style: AppText.body(15, color: AppColors.inkSub)),

              const SizedBox(height: 36),

              // ── Form card ──────────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Phone', style: AppText.body(13, color: AppColors.inkSub)),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _phoneCtrl,
                    hint: 'Enter your phone number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 16),
                  Text('Password', style: AppText.body(13, color: AppColors.inkSub)),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _passwordCtrl,
                    hint: 'Enter your password',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20, color: AppColors.inkMuted),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sign In button
                  Consumer<FirebaseAuthProvider>(
                    builder: (context, provider, _) => AppPrimaryBtn(
                      label: 'Sign In',
                      icon: Icons.login_rounded,
                      loading: provider.loading,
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
                ]),
              ),

              const SizedBox(height: 16),

              // ── Divider ─────────────────────────────────────────────────────
              Row(children: [
                const Expanded(child: Divider(color: AppColors.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text('or', style: AppText.body(13, color: AppColors.inkMuted)),
                ),
                const Expanded(child: Divider(color: AppColors.border)),
              ]),

              const SizedBox(height: 16),

              // ── Google button ──────────────────────────────────────────────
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

              const SizedBox(height: 28),

              // ── Footer links ───────────────────────────────────────────────
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text("Don't have an account? ", style: AppText.body(14, color: AppColors.inkSub)),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/signup'),
                  child: Text('Sign Up', style: AppText.head(14, color: AppColors.purple)),
                ),
              ]),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text('← Back to Home', style: AppText.body(13, color: AppColors.inkMuted)),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }
}

// GoogleSignInBtn moved to lib/shared/widgets/google_sign_in_btn.dart
