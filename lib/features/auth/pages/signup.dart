import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/ds.dart';
import '../../../core/widgets/flo.dart';
import '../provider/auth_provider.dart';
import '../widgets/auth_parts.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _name = TextEditingController();
  final _account = TextEditingController();
  final _password = TextEditingController();
  final _again = TextEditingController();
  final _email = TextEditingController();
  bool _teacher = false;
  bool _phone = false;
  Map<String, String> _errors = {};
  String? _problem;

  @override
  void initState() {
    super.initState();
    _account.addListener(() {
      // Digits and no "@" or letters: they are typing a phone number.
      final text = _account.text;
      final phone =
          RegExp(r'\d').hasMatch(text) && !RegExp('[a-zA-Z@]').hasMatch(text);
      if (phone != _phone) setState(() => _phone = phone);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _account.dispose();
    _password.dispose();
    _again.dispose();
    _email.dispose();
    super.dispose();
  }

  void _enter() =>
      Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);

  Future<void> _signUp() async {
    final password = _password.text.trim();
    setState(() {
      _problem = null;
      _errors = {
        if (_name.text.trim().isEmpty) 'name': 'What should Flo call you?',
        if (FirebaseAuthProvider.accountFor(_account.text) == null)
          'account': FirebaseAuthProvider.badAccount,
        if (_phone &&
            _email.text.trim().isNotEmpty &&
            FirebaseAuthProvider.emailFrom(_email.text) == null)
          'email': 'Check this email, or leave the box empty.',
        if (password.length < 6) 'password': 'Use at least 6 characters.',
        if (password.length >= 6 && _again.text.trim() != password)
          'again': 'The two passwords are not the same.',
      };
    });
    if (_errors.isNotEmpty) return;
    final problem = await context.read<FirebaseAuthProvider>().signUp(
      typed: _account.text,
      password: password,
      name: _name.text.trim(),
      teacher: _teacher,
      grownUpEmail: _phone ? _email.text : '',
    );
    if (!mounted) return;
    if (problem == null) return _enter();
    setState(() => _problem = problem);
  }

  Future<void> _google() async {
    setState(() => _problem = null);
    final result = await context
        .read<FirebaseAuthProvider>()
        .continueWithGoogle(teacher: _teacher);
    if (!mounted) return;
    if (result.signedIn) return _enter();
    setState(() => _problem = result.problem);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<FirebaseAuthProvider>().loading;
    return AuthPage(
      title: "Let's get started!",
      eyes: FloEyes.open,
      children: [
        Text(
          'Who is this account for?',
          textAlign: TextAlign.center,
          style: AppText.body(18, w: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        RolePicker(
          teacher: _teacher,
          onPicked: (t) => setState(() => _teacher = t),
        ),
        const SizedBox(height: 14),
        if (!_teacher) ...[
          const NoteBox(
            'Ask a grown-up to help you with this page.',
            icon: Icons.family_restroom_rounded,
          ),
          const SizedBox(height: 14),
        ],
        GoogleButton('Sign up with Google', onTap: busy ? null : _google),
        const OrLine(),
        if (_problem case final problem?) ...[
          NoteBox.problem(problem),
          const SizedBox(height: 14),
        ],
        AutofillGroup(
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _name,
                  label: _teacher ? 'Your name' : 'First name',
                  icon: Icons.badge_outlined,
                  capitalization: TextCapitalization.words,
                  autofillHints: [
                    _teacher ? AutofillHints.name : AutofillHints.givenName,
                  ],
                  error: _errors['name'],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _account,
                  label:
                      _teacher
                          ? 'Email or phone number'
                          : "A grown-up's email or phone number",
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username],
                  error: _errors['account'],
                ),
                const SizedBox(height: 6),
                if (_phone) ...[
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _email,
                    label:
                        _teacher
                            ? 'Your email (you can skip this)'
                            : "A grown-up's email (you can skip this)",
                    icon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    error: _errors['email'],
                  ),
                  const SizedBox(height: 8),
                  const NoteBox(
                    "If you skip this, you won't be able to reset your "
                    'password if you forget it.',
                    icon: Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Check the spelling. On another phone or computer, sign in '
                    'with this email.',
                    style: AppText.body(16, color: AppColors.inkSub),
                  ),
                ] else
                  Text(
                    'With an email, you can reset a forgotten password.',
                    style: AppText.body(16, color: AppColors.inkSub),
                  ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  hint: 'At least 6 characters',
                  isNew: true,
                  error: _errors['password'],
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _again,
                  label: 'Password again',
                  isNew: true,
                  error: _errors['again'],
                  onSubmitted: (_) => _signUp(),
                ),
                const SizedBox(height: 20),
                AppButton(
                  _teacher ? 'Make my teacher account' : 'Make my account',
                  big: true,
                  loading: busy,
                  onTap: _signUp,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: AppTextButton(
            'Already have an account? Sign in',
            onTap: () => Navigator.pushReplacementNamed(context, '/signin'),
          ),
        ),
      ],
    );
  }
}
