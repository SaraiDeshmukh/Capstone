import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import '../../auth/provider/auth_provider.dart';
import 'package:first_app/shared/widgets/google_sign_in_btn.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage>
    with SingleTickerProviderStateMixin {
  final _nameCtrl            = TextEditingController();
  final _phoneCtrl           = TextEditingController();
  final _passwordCtrl        = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscurePass    = true;
  bool _obscureConfirm = true;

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
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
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
                    colors: [AppColors.teal, Color(0xFF1DA79F)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: AppShadows.glow(AppColors.teal),
                ),
                child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 20),
              Text('Create Account', style: AppText.head(28)),
              const SizedBox(height: 6),
              Text('Start your reading journey today', style: AppText.body(15, color: AppColors.inkSub)),

              const SizedBox(height: 36),

              // ── Form card ──────────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Your Name'),
                  AppTextField(controller: _nameCtrl, hint: 'Enter your full name', icon: Icons.badge_outlined),

                  const SizedBox(height: 16),
                  _label('Phone Number'),
                  AppTextField(
                    controller: _phoneCtrl,
                    hint: 'Enter your phone number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),

                  const SizedBox(height: 16),
                  _label('Password'),
                  AppTextField(
                    controller: _passwordCtrl,
                    hint: 'Create a password',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscurePass,
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20, color: AppColors.inkMuted),
                      onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    ),
                  ),

                  const SizedBox(height: 16),
                  _label('Confirm Password'),
                  AppTextField(
                    controller: _confirmPasswordCtrl,
                    hint: 'Re-enter your password',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscureConfirm,
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20, color: AppColors.inkMuted),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Consumer<FirebaseAuthProvider>(
                    builder: (context, provider, _) => AppPrimaryBtn(
                      label: 'Create Account',
                      icon: Icons.rocket_launch_rounded,
                      loading: provider.loading,
                      color: AppColors.teal,
                      onTap: () async {
                        if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Passwords do not match')));
                          return;
                        }
                        final ok = await provider.signUp(
                          _phoneCtrl.text.trim(),
                          _passwordCtrl.text.trim(),
                          _nameCtrl.text.trim(),
                        );
                        if (ok && context.mounted) {
                          await context.read<UserSession>().init();
                          Navigator.pushReplacementNamed(context, '/dashboard');
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sign up failed. Please try again.')));
                        }
                      },
                    ),
                  ),
                ]),
              ),

              const SizedBox(height: 16),

              Row(children: [
                const Expanded(child: Divider(color: AppColors.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text('or', style: AppText.body(13, color: AppColors.inkMuted)),
                ),
                const Expanded(child: Divider(color: AppColors.border)),
              ]),

              const SizedBox(height: 16),

              Consumer<FirebaseAuthProvider>(
                builder: (context, provider, _) => GoogleSignInBtn(
                  label: 'Sign up with Google',
                  onTap: () async {
                    try {
                      await provider.signInWithGoogleRedirect();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Sign up failed: $e')));
                      }
                    }
                  },
                ),
              ),

              const SizedBox(height: 28),

              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Already have an account? ', style: AppText.body(14, color: AppColors.inkSub)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text('Sign In', style: AppText.head(14, color: AppColors.purple)),
                ),
              ]),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: AppText.body(13, color: AppColors.inkSub)),
  );
}
