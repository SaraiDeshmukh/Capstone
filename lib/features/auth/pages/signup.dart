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

  /// A phone shows the form in two halves; this is true on the second.
  bool _second = false;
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

  /// What is wrong with the boxes about how to reach them.
  Map<String, String> _contactErrors() {
    final typed = _account.text;
    final account = FirebaseAuthProvider.accountFor(typed);
    return {
      if (_teacher && account == null)
        'account': FirebaseAuthProvider.badAccount,
      if (!_teacher && (account == null || typed.contains('@')))
        'account': 'Type a 10-digit phone number.',
      if (_wantsEmail &&
          _email.text.trim().isNotEmpty &&
          FirebaseAuthProvider.emailFrom(_email.text) == null)
        'email': 'Check this email, or leave the box empty.',
    };
  }

  /// A child's account always has the email box. A teacher's has it once a
  /// phone number is typed.
  bool get _wantsEmail => !_teacher || _phone;

  void _next() {
    setState(() {
      _problem = null;
      _errors = _contactErrors();
      _second = _errors.isEmpty;
    });
  }

  Future<void> _signUp() async {
    final password = _password.text.trim();
    setState(() {
      _problem = null;
      _errors = {
        if (_name.text.trim().isEmpty) 'name': 'What should Flo call you?',
        ..._contactErrors(),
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
      grownUpEmail: _wantsEmail ? _email.text : '',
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

  List<Widget> _who(bool busy, bool phone) => [
    if (!phone) ...[
      Text(
        'Who is this account for?',
        textAlign: TextAlign.center,
        style: AppText.body(18, w: FontWeight.w800),
      ),
      const SizedBox(height: 10),
    ],
    RolePicker(
      teacher: _teacher,
      onPicked:
          (t) => setState(() {
            _teacher = t;
            _errors = {};
          }),
    ),
    SizedBox(height: phone ? 6 : 14),
    if (!_teacher) ...[
      if (phone)
        Text(
          'Grown-ups, help with this page.',
          textAlign: TextAlign.center,
          style: AppText.body(14, w: FontWeight.w800),
        )
      else
        const NoteBox(
          'Ask a grown-up to help you with this page.',
          icon: Icons.family_restroom_rounded,
        ),
      SizedBox(height: phone ? 6 : 14),
    ],
    GoogleButton('Sign up with Google', onTap: busy ? null : _google),
    const OrLine(),
  ];

  List<Widget> _nameBox(bool phone) => [
    AppTextField(
      controller: _name,
      compact: phone,
      label: _teacher ? 'Your name' : 'First name',
      icon: Icons.badge_outlined,
      capitalization: TextCapitalization.words,
      autofillHints: [_teacher ? AutofillHints.name : AutofillHints.givenName],
      error: _errors['name'],
    ),
    SizedBox(height: phone ? 8 : 16),
  ];

  List<Widget> _contactBoxes(bool phone) => [
    AppTextField(
      controller: _account,
      compact: phone,
      label: _teacher ? 'Email or phone number' : 'Phone number',
      icon: _teacher ? Icons.person_outline_rounded : Icons.phone_outlined,
      keyboardType: _teacher ? TextInputType.emailAddress : TextInputType.phone,
      autofillHints: [
        _teacher ? AutofillHints.username : AutofillHints.telephoneNumber,
      ],
      error: _errors['account'],
    ),
    if (_wantsEmail) ...[
      SizedBox(height: phone ? 8 : 16),
      AppTextField(
        controller: _email,
        compact: phone,
        label: _teacher ? 'Your email (optional)' : 'Email (optional)',
        icon: Icons.mail_outline_rounded,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        error: _errors['email'],
      ),
    ],
    const SizedBox(height: 6),
    ValueListenableBuilder(
      valueListenable: _email,
      builder:
          (_, typed, __) => Text(
            !_wantsEmail
                ? 'With an email, you can reset a forgotten password.'
                : typed.text.trim().isEmpty
                ? "If you skip this, you won't be able to reset your "
                    'password if you forget it.'
                : 'Check the spelling. On another phone or computer, sign in '
                    'with this email.',
            style: AppText.body(phone ? 14 : 16, color: AppColors.inkSub),
          ),
    ),
  ];

  List<Widget> _passwordBoxes(bool busy, bool phone) => [
    PasswordField(
      controller: _password,
      compact: phone,
      hint: 'At least 6 characters',
      isNew: true,
      error: _errors['password'],
    ),
    SizedBox(height: phone ? 8 : 16),
    PasswordField(
      controller: _again,
      compact: phone,
      label: 'Password again',
      isNew: true,
      error: _errors['again'],
      onSubmitted: (_) => _signUp(),
    ),
    SizedBox(height: phone ? 12 : 20),
    AppButton(
      _teacher ? 'Make my teacher account' : 'Make my account',
      big: !phone,
      loading: busy,
      onTap: _signUp,
    ),
  ];

  Widget _card(bool phone, List<Widget> children) => AutofillGroup(
    child: AppCard(
      padding: EdgeInsets.all(phone ? 12 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<FirebaseAuthProvider>().loading;
    final phone = isPhone(context);
    final second = phone && _second;
    final problem = [
      if (_problem case final problem?) ...[
        NoteBox.problem(problem),
        SizedBox(height: phone ? 8 : 14),
      ],
    ];
    final signIn = [
      SizedBox(height: phone ? 0 : 16),
      Center(
        child: AppTextButton(
          'Already have an account? Sign in',
          onTap: () => Navigator.pushReplacementNamed(context, '/signin'),
        ),
      ),
    ];
    return AuthPage(
      title: second ? 'Nearly done!' : "Let's get started!",
      eyes: FloEyes.open,
      // The first half is the longer one.
      headingFrom: second ? 540 : 660,
      onBack: second ? () => setState(() => _second = false) : null,
      children: [
        if (!second) ..._who(busy, phone),
        ...problem,
        _card(phone, [
          if (!phone) ...[
            ..._nameBox(phone),
            ..._contactBoxes(phone),
            const SizedBox(height: 16),
            ..._passwordBoxes(busy, phone),
          ] else if (!_second) ...[
            ..._contactBoxes(phone),
            const SizedBox(height: 8),
            AppButton('Next', onTap: busy ? null : _next),
          ] else ...[
            ..._nameBox(phone),
            ..._passwordBoxes(busy, phone),
          ],
        ]),
        ...signIn,
      ],
    );
  }
}
