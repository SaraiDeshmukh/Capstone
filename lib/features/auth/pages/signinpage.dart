import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/class_code_service.dart';
import '../../../core/theme/ds.dart';
import '../provider/auth_provider.dart';
import '../widgets/auth_parts.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _account = TextEditingController();
  final _password = TextEditingController();
  String? _accountError;
  String? _passwordError;
  String? _problem;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  void _enter() =>
      Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);

  Future<void> _signIn() async {
    setState(() {
      _problem = null;
      _accountError =
          FirebaseAuthProvider.accountFor(_account.text) == null
              ? FirebaseAuthProvider.badAccount
              : null;
      _passwordError =
          _password.text.trim().isEmpty ? 'Type your password.' : null;
    });
    if (_accountError != null || _passwordError != null) return;
    final problem = await context.read<FirebaseAuthProvider>().login(
      _account.text,
      _password.text,
    );
    if (!mounted) return;
    if (problem == null) return _enter();
    setState(() => _problem = problem);
  }

  Future<void> _google() async {
    setState(() => _problem = null);
    final result =
        await context.read<FirebaseAuthProvider>().continueWithGoogle();
    if (!mounted) return;
    if (result.isNew) {
      final teacher = await askIfTeacher(context) ?? false;
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (teacher && uid != null) {
        await ClassCodeService.registerAsTeacher(uid);
      }
      if (!mounted) return;
    }
    if (result.signedIn) return _enter();
    setState(() => _problem = result.problem);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<FirebaseAuthProvider>().loading;
    final phone = isPhone(context);
    return AuthPage(
      title: 'Welcome back!',
      children: [
        if (_problem case final problem?) ...[
          NoteBox.problem(problem),
          const SizedBox(height: 14),
        ],
        AutofillGroup(
          child: AppCard(
            padding: EdgeInsets.all(phone ? 12 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _account,
                  compact: phone,
                  label: 'Phone number or email',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username],
                  error: _accountError,
                ),
                SizedBox(height: phone ? 8 : 16),
                PasswordField(
                  compact: phone,
                  controller: _password,
                  error: _passwordError,
                  onSubmitted: (_) => _signIn(),
                ),
                SizedBox(height: phone ? 12 : 18),
                AppButton(
                  'Sign in',
                  big: !phone,
                  loading: busy,
                  onTap: _signIn,
                ),
                SizedBox(height: phone ? 0 : 4),
                Center(
                  child: AppTextButton(
                    'Forgot your password?',
                    onTap: () => showForgotPassword(context, _account.text),
                  ),
                ),
              ],
            ),
          ),
        ),
        const OrLine(),
        GoogleButton('Continue with Google', onTap: busy ? null : _google),
        SizedBox(height: phone ? 4 : 16),
        Center(
          child: AppTextButton(
            'New here? Make an account',
            onTap: () => Navigator.pushReplacementNamed(context, '/signup'),
          ),
        ),
      ],
    );
  }
}

/// Helps someone who can't remember their password. What works depends on how
/// the account was made, so it says so.
Future<void> showForgotPassword(BuildContext context, String typed) =>
    showDialog(
      context: context,
      builder: (_) => _ForgotPasswordDialog(typed.contains('@') ? typed : ''),
    );

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog(this.email);
  final String email;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final _email = TextEditingController(text: widget.email);
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = FirebaseAuthProvider.emailFrom(_email.text);
    if (email == null || FirebaseAuthProvider.isPhoneAccount(email)) {
      setState(() => _error = FirebaseAuthProvider.badEmail);
      return;
    }
    final problem = await context
        .read<FirebaseAuthProvider>()
        .sendPasswordEmail(email);
    if (!mounted) return;
    setState(() {
      _error = problem;
      _sent = problem == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<FirebaseAuthProvider>().loading;
    return AppDialog(
      title: 'Forgot your password?',
      children: [
        Text(
          "Don't worry, it happens! Ask a grown-up to help you.",
          style: AppText.body(17),
        ),
        const SizedBox(height: 18),
        Text('If you gave us an email', style: AppText.head(19)),
        const SizedBox(height: 8),
        if (_sent)
          const NoteBox(
            'If there is an account with this email, a link to choose a new '
            'password is on its way. Look in the spam folder too.',
            icon: Icons.mark_email_read_rounded,
            color: AppColors.leafLight,
          )
        else ...[
          AppTextField(
            controller: _email,
            label: 'Email',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            error: _error,
            onSubmitted: (_) => _send(),
          ),
          const SizedBox(height: 12),
          AppButton('Send me a link', loading: busy, onTap: _send),
        ],
        const SizedBox(height: 22),
        Text('If you only gave a phone number', style: AppText.head(19)),
        const SizedBox(height: 6),
        Text(
          'Did a grown-up add their Google account to yours? Then tap '
          '“Continue with Google” on the sign-in page. After that you can '
          'change the password on the Profile page.\n\nIf not, we can\'t send '
          'you a new password. Make a new account and add an email, so this '
          'can\'t happen again.',
          style: AppText.body(16),
        ),
        const SizedBox(height: 18),
        AppButton.outline(
          'Back to sign in',
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
