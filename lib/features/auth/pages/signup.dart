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
  bool _isEducator     = false;   // ← role toggle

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

  // ── Sign-up handler ────────────────────────────────────────────────────────

  Future<void> _submit(FirebaseAuthProvider provider) async {
    final name  = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final pass  = _passwordCtrl.text.trim();

    if (name.isEmpty) {
      _snack('Please enter your name.');
      return;
    }
    if (phone.length != 10) {
      _snack('Please enter a valid 10-digit phone number.');
      return;
    }
    if (pass.isEmpty) {
      _snack('Please enter a password.');
      return;
    }
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      _snack('Passwords do not match.');
      return;
    }

    final ok = await provider.signUp(phone, pass, name);
    if (!mounted) return;

    if (!ok) {
      _snack('Sign up failed. Please try again.');
      return;
    }

    // Initialise the UserSession so the dashboard has fresh data.
    await context.read<UserSession>().init();

    // If the user chose educator, upgrade their role and generate a class code.
    if (_isEducator) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await ClassCodeService.registerAsTeacher(uid);
          UserSession.setRoleLocal('teacher');
        } catch (e) {
          // Non-fatal: they land on dashboard and can retry via the educator card.
          debugPrint('SignUpPage: educator registration failed — $e');
        }
      }
    }

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final accentColor = _isEducator ? AppColors.purple : AppColors.teal;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const SizedBox(height: 32),

              // ── Header icon ───────────────────────────────────────────────
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 64, height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isEducator
                        ? [AppColors.purple, AppColors.purpleDark]
                        : [AppColors.teal, const Color(0xFF1DA79F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: AppShadows.glow(accentColor),
                ),
                child: Icon(
                  _isEducator ? Icons.school_rounded : Icons.person_add_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 20),
              Text('Create Account', style: AppText.head(28)),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _isEducator
                      ? 'Set up your educator account'
                      : 'Start your reading journey today',
                  key: ValueKey(_isEducator),
                  style: AppText.body(15, color: AppColors.inkSub),
                ),
              ),

              const SizedBox(height: 28),

              // ── Role picker ───────────────────────────────────────────────
              _RolePicker(
                isEducator: _isEducator,
                onChanged: (v) => setState(() => _isEducator = v),
              ),

              const SizedBox(height: 24),

              // ── Form card ─────────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                        _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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
                        _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 20, color: AppColors.inkMuted,
                      ),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Consumer<FirebaseAuthProvider>(
                    builder: (context, provider, _) => AppPrimaryBtn(
                      label: _isEducator ? 'Create Educator Account' : 'Create Account',
                      icon: _isEducator ? Icons.school_rounded : Icons.rocket_launch_rounded,
                      loading: provider.loading,
                      color: accentColor,
                      onTap: () => _submit(provider),
                    ),
                  ),

                  // Educator note
                  if (_isEducator) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.purpleLight,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(children: [
                        const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.purple),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "A unique class code will be generated for you after sign-up.",
                            style: AppText.body(12, color: AppColors.purple),
                          ),
                        ),
                      ]),
                    ),
                  ],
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

// ─────────────────────────────────────────────────────────────────────────────
// Role picker widget
// ─────────────────────────────────────────────────────────────────────────────

class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.isEducator, required this.onChanged});

  final bool isEducator;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _RoleCard(
        icon:       Icons.menu_book_rounded,
        label:      'Student',
        sublabel:   'Learn and improve',
        color:      AppColors.teal,
        lightColor: AppColors.tealLight,
        selected:   !isEducator,
        onTap:      () => onChanged(false),
      )),
      const SizedBox(width: 12),
      Expanded(child: _RoleCard(
        icon:       Icons.school_rounded,
        label:      'Educator',
        sublabel:   'Teach and track',
        color:      AppColors.purple,
        lightColor: AppColors.purpleLight,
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
  final String   label;
  final String   sublabel;
  final Color    color;
  final Color    lightColor;
  final bool     selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? lightColor : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1.5,
          ),
          boxShadow: selected ? AppShadows.soft : null,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 20, color: selected ? color : AppColors.inkMuted),
            const Spacer(),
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
          const SizedBox(height: 10),
          Text(label, style: AppText.head(14, color: selected ? color : AppColors.ink)),
          const SizedBox(height: 2),
          Text(sublabel, style: AppText.body(11, color: selected ? color.withOpacity(0.7) : AppColors.inkMuted)),
        ]),
      ),
    );
  }
}
