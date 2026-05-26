import 'package:firebase_auth/firebase_auth.dart';
import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/class_code_service.dart';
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
  bool _isEducator     = false;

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
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(FirebaseAuthProvider provider) async {
    final name  = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final pass  = _passwordCtrl.text.trim();

    if (name.isEmpty)           { _snack('Please enter your name.'); return; }
    if (phone.length != 10)     { _snack('Please enter a valid 10-digit phone number.'); return; }
    if (pass.isEmpty)           { _snack('Please enter a password.'); return; }
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      _snack('Passwords do not match.');
      return;
    }

    final ok = await provider.signUp(phone, pass, name);
    if (!mounted) return;
    if (!ok) { _snack('Sign up failed. Please try again.'); return; }

    await context.read<UserSession>().init();

    if (_isEducator) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await ClassCodeService.registerAsTeacher(uid);
          UserSession.setRoleLocal('teacher');
        } catch (e) {
          debugPrint('SignUpPage: educator registration failed — $e');
        }
      }
    }

    if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final accentColor = _isEducator ? AppColors.sky : AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: DotGridBackground(
        child: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(children: [

            // ── Warm cream header ─────────────────────────────────────────────
            RfPageHeader(
              title: 'Create Account',
              backgroundColor: AppColors.pageBg,
              subtitle: _isEducator
                  ? 'Set up your educator account'
                  : 'Start your reading adventure today!',
              trailing: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isEducator ? AppColors.sky : AppColors.leaf,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: AppShadows.pop,
                ),
                child: Icon(
                  _isEducator
                      ? Icons.school_rounded
                      : Icons.auto_stories_rounded,
                  size: 18,
                  color: AppColors.ink,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Column(children: [
                const SizedBox(height: 24),

                // ── Role picker ───────────────────────────────────────────────
                _RolePicker(
                  isEducator: _isEducator,
                  onChanged: (v) => setState(() => _isEducator = v),
                ),

                const SizedBox(height: 20),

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
                      _label('Your Name'),
                      AppTextField(
                        controller: _nameCtrl,
                        hint: 'Enter your full name',
                        icon: Icons.badge_outlined,
                      ),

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
                          icon: Icon(
                            _obscurePass
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20, color: AppColors.inkMuted,
                          ),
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
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20, color: AppColors.inkMuted,
                          ),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),

                      const SizedBox(height: 26),

                      Consumer<FirebaseAuthProvider>(
                        builder: (context, provider, _) => AppPrimaryBtn(
                          label: _isEducator
                              ? 'Create Educator Account'
                              : 'Start Learning',
                          loading: provider.loading,
                          color: _isEducator
                              ? AppColors.sky
                              : AppColors.primary,
                          onTap: () => _submit(provider),
                        ),
                      ),

                      // Educator note
                      if (_isEducator) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.sky.withOpacity(0.20),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.ink, width: 2),
                          ),
                          child: Row(children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 15, color: AppColors.ink),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "A unique class code will be generated after sign-up.",
                                style: AppText.body(12, color: AppColors.ink),
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Row(children: [
                  const Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('or',
                        style: AppText.body(13, color: AppColors.inkMuted)),
                  ),
                  const Expanded(child: Divider(color: AppColors.border)),
                ]),

                const SizedBox(height: 20),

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

                const SizedBox(height: 32),

                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('Already have an account? ',
                      style: AppText.body(14, color: AppColors.inkSub)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text('Sign In',
                        style: AppText.head(14, color: accentColor)),
                  ),
                ]),
                const SizedBox(height: 40),
              ]),
            ),
          ]),
        ),
      ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: AppText.head(13, color: AppColors.inkSub, w: FontWeight.w600)),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Role picker
// ─────────────────────────────────────────────────────────────────────────────

class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.isEducator, required this.onChanged});
  final bool isEducator;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _RoleCard(
        icon:       Icons.auto_stories_rounded,
        label:      'Student',
        sublabel:   'Learn and improve',
        color:      AppColors.leaf,
        lightColor: AppColors.leaf.withOpacity(0.18),
        selected:   !isEducator,
        onTap:      () => onChanged(false),
      )),
      const SizedBox(width: 12),
      Expanded(child: _RoleCard(
        icon:       Icons.school_rounded,
        label:      'Educator',
        sublabel:   'Teach and track',
        color:      AppColors.sky,
        lightColor: AppColors.sky.withOpacity(0.18),
        selected:   isEducator,
        onTap:      () => onChanged(true),
      )),
    ]);
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.lightColor,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String sublabel;
  final Color  color;
  final Color  lightColor;
  final bool   selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? lightColor : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl2),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: selected ? AppShadows.popLg : AppShadows.pop,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: selected ? color : AppColors.inkMuted, size: 22),
            const Spacer(),
            // Radio dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 18, height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : Colors.transparent,
                border: Border.all(
                  color: selected ? color : AppColors.border,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 11, color: Colors.white)
                  : null,
            ),
          ]),
          const SizedBox(height: 12),
          Text(label,
              style: AppText.head(14,
                  color: selected ? color : AppColors.ink)),
          const SizedBox(height: 2),
          Text(sublabel,
              style: AppText.body(11,
                  color: selected ? color.withOpacity(0.72) : AppColors.inkMuted)),
        ]),
      ),
    );
  }
}
