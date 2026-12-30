import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/dyslexia_settings.dart';
import '../../../core/local/user_session.dart';
import '../../../core/services/class_code_service.dart';
import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/utils/links.dart';
import '../../auth/provider/auth_provider.dart';
import '../../auth/widgets/auth_parts.dart';

/// The Profile page: name, reading help, and the parts for grown-ups.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.showBack = true});
  final bool showBack;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _busy = false;

  Future<void> _signOut() async {
    final hasPassword = context.read<FirebaseAuthProvider>().hasPassword;
    final yes = await askYesNo(
      context,
      title: 'Sign out?',
      message:
          hasPassword
              ? 'Everything you did is saved. You need the password to come back '
                  'in.'
              : 'Everything you did is saved. You can come back in with Google.',
      yes: 'Sign out',
      no: 'Stay here',
    );
    if (!yes || !mounted) return;
    final session = context.read<UserSession>();
    await FirebaseAuth.instance.signOut();
    session.clear();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    }
  }

  Future<void> _rename() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(UserSession.studentName),
    );
    if (name != null && name.isNotEmpty) await UserSession.setUserName(name);
  }

  Future<void> _becomeTeacher() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (_) => const _GrownUpCheck(),
    );
    final uid = UserSession.uid;
    if (sure != true || uid == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final code = await ClassCodeService.registerAsTeacher(uid);
      UserSession.setClassCodeLocal(code);
      UserSession.setRoleLocal('teacher');
      if (mounted) {
        showNote(context, 'This is a teacher account now.');
        // The dashboard shows the class page for teachers.
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    } catch (e) {
      debugPrint('becomeTeacher: $e');
      if (mounted) {
        showNote(context, 'That did not work. Check your internet connection.');
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _addGoogle() async {
    final auth = context.read<FirebaseAuthProvider>();
    final problem = await auth.addGoogle();
    if (!mounted) return;
    setState(() {});
    if (problem != null) {
      showNote(context, problem);
    } else if (auth.hasGoogle) {
      showNote(context, 'Done! You can now also sign in with Google.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();
    final reading = context.watch<DyslexiaSettings>();
    final auth = context.watch<FirebaseAuthProvider>();
    final user = FirebaseAuth.instance.currentUser;
    final teacher = UserSession.isTeacher;
    final email = user?.email ?? '';
    final signedInWith =
        FirebaseAuthProvider.isPhoneAccount(email)
            ? 'Phone number ${email.split('@').first}'
            : email;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: PageHeader(
        teacher ? 'Settings' : 'My profile',
        showBack: widget.showBack,
      ),
      body: PageScroll(
        max: 640,
        children: [
          AppCard(
            color: AppColors.lilac,
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  child: Text(
                    session.name.isEmpty ? 'R' : session.name[0].toUpperCase(),
                    style: AppText.head(30),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.head(26),
                      ),
                      const SizedBox(height: 4),
                      AppTag(
                        teacher ? 'Teacher' : levelName(UserSession.cefrLevel),
                      ),
                    ],
                  ),
                ),
                RoundIconButton(
                  Icons.edit_rounded,
                  label: 'Change the name',
                  onTap: _rename,
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const SectionTitle('Reading help'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchRow(
                  icon: Icons.text_fields_rounded,
                  title: 'Easier letters',
                  note:
                      'Dyslexia-friendly: clearer letters, with more space '
                      'around them.',
                  value: reading.dyslexiaMode,
                  onChanged: reading.setDyslexiaMode,
                ),
                if (reading.dyslexiaMode) ...[
                  const Divider(height: 20, color: AppColors.creamSoft),
                  SwitchRow(
                    icon: Icons.straighten_rounded,
                    title: 'Reading ruler',
                    note:
                        'A bright band to help you follow the lines. Drag it up '
                        'and down.',
                    value: reading.rulerEnabled,
                    onChanged: reading.setRulerEnabled,
                  ),
                ],
                const Divider(height: 20, color: AppColors.creamSoft),
                ValueListenableBuilder<bool>(
                  valueListenable: Speaker.instance.floTalks,
                  builder:
                      (_, on, __) => SwitchRow(
                        icon: Icons.campaign_rounded,
                        title: 'Flo tells me what to do',
                        note: 'Flo talks when a game opens.',
                        value: on,
                        onChanged: Speaker.instance.setFloTalks,
                      ),
                ),
                const Divider(height: 20, color: AppColors.creamSoft),
                ValueListenableBuilder<bool>(
                  valueListenable: Speaker.instance.autoRead,
                  builder:
                      (_, on, __) => SwitchRow(
                        icon: Icons.record_voice_over_rounded,
                        title: 'Read the questions to me',
                        note: 'Flo reads each question out loud.',
                        value: on,
                        onChanged: Speaker.instance.setAutoRead,
                      ),
                ),
                const Divider(height: 20, color: AppColors.creamSoft),
                Row(
                  children: [
                    const Icon(Icons.speed_rounded, size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Voice speed',
                        style: AppText.body(17, w: FontWeight.w800),
                      ),
                    ),
                    const SpeakButton(
                      'This is how fast I read.',
                      label: 'Try the voice',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const SpeedPicker(),
              ],
            ),
          ),
          const SizedBox(height: 26),
          SectionTitle(teacher ? 'Account' : 'For grown-ups'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (signedInWith.isNotEmpty) ...[
                  Text(
                    'Signed in with',
                    style: AppText.body(16, color: AppColors.inkSub),
                  ),
                  Text(
                    signedInWith,
                    style: AppText.body(17, w: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                ],
                if (auth.hasPassword &&
                    FirebaseAuthProvider.isPhoneAccount(email)) ...[
                  Text(
                    'Without ${teacher ? 'an' : "a grown-up's"} email, you '
                    "won't be able to reset the password if you forget it.",
                    style: AppText.body(16),
                  ),
                  const SizedBox(height: 8),
                  AppButton.outline(
                    teacher ? 'Add an email' : "Add a grown-up's email",
                    icon: Icons.mail_outline_rounded,
                    onTap:
                        () => showDialog(
                          context: context,
                          builder: (_) => const _EmailDialog(),
                        ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (auth.hasPassword && !auth.hasGoogle) ...[
                  Text(
                    FirebaseAuthProvider.isPhoneAccount(email)
                        ? 'You can also add '
                            '${teacher ? 'a' : "a grown-up's"} Google account.'
                        : 'You can also sign in with Google.',
                    style: AppText.body(16),
                  ),
                  const SizedBox(height: 8),
                  GoogleButton(
                    'Add a Google account',
                    onTap: auth.loading ? null : _addGoogle,
                  ),
                  const SizedBox(height: 14),
                ],
                if (auth.hasPassword) ...[
                  AppButton.outline(
                    'Change the password',
                    icon: Icons.lock_reset_rounded,
                    onTap:
                        () => showDialog(
                          context: context,
                          builder: (_) => const _PasswordDialog(),
                        ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (!teacher) ...[
                  AppButton.outline(
                    "I'm a teacher",
                    icon: Icons.school_rounded,
                    onTap: _busy ? null : _becomeTeacher,
                  ),
                  const SizedBox(height: 10),
                ],
                AppButton.outline(
                  'Sign out',
                  icon: Icons.logout_rounded,
                  onTap: _signOut,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: AppTextButton(
              'How ReadFlow works',
              icon: Icons.open_in_new_rounded,
              onTap: () => openLink(howItWorksUrl),
            ),
          ),
          Pressable(
            label: 'Pictures: OpenMoji, CC BY-SA 4.0. Opens openmoji.org',
            onTap: () => openLink('https://openmoji.org'),
            builder:
                (_, __) => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Pictures: OpenMoji, CC BY-SA 4.0',
                    textAlign: TextAlign.center,
                    style: AppText.fine(14),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.name);
  final String name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text.trim());

  @override
  Widget build(BuildContext context) => AppDialog(
    title: 'What should we call you?',
    children: [
      AppTextField(
        controller: _name,
        label: 'Name',
        maxLength: 40,
        autofocus: true,
        capitalization: TextCapitalization.words,
        onSubmitted: (_) => _save(),
      ),
      const SizedBox(height: 18),
      AppButton('Save', onTap: _save),
      const SizedBox(height: 10),
      AppButton.outline('Cancel', onTap: () => Navigator.pop(context)),
    ],
  );
}

/// A sum a young child can't do yet, so that nobody becomes a teacher by
/// accident.
class _GrownUpCheck extends StatefulWidget {
  const _GrownUpCheck();
  @override
  State<_GrownUpCheck> createState() => _GrownUpCheckState();
}

class _GrownUpCheckState extends State<_GrownUpCheck> {
  final _answer = TextEditingController();
  final int _a = 12 + Random().nextInt(7);
  final int _b = 6 + Random().nextInt(4);
  String? _error;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _check() {
    if (int.tryParse(_answer.text.trim()) == _a * _b) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'That is not right. Ask a grown-up to help.');
    }
  }

  @override
  Widget build(BuildContext context) => AppDialog(
    title: 'Change to a teacher account?',
    children: [
      Text(
        'You get a class code for your students and see how they are '
        'doing. The pages for children go away on this account.',
        style: AppText.body(17),
      ),
      const SizedBox(height: 16),
      AppTextField(
        controller: _answer,
        label: 'For grown-ups only: what is $_a × $_b?',
        keyboardType: TextInputType.number,
        error: _error,
        onSubmitted: (_) => _check(),
      ),
      const SizedBox(height: 18),
      AppButton('Yes, I teach', onTap: _check),
      const SizedBox(height: 10),
      AppButton.outline('Cancel', onTap: () => Navigator.pop(context, false)),
    ],
  );
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();
  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _old = TextEditingController();
  final _next = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _old.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_next.text.trim().length < 6) {
      setState(() => _error = 'Use at least 6 characters.');
      return;
    }
    final problem = await context.read<FirebaseAuthProvider>().changePassword(
      current: _old.text,
      next: _next.text,
    );
    if (!mounted) return;
    if (problem != null) return setState(() => _error = problem);
    Navigator.pop(context);
    showNote(context, 'The password has been changed.');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<FirebaseAuthProvider>();
    return AppDialog(
      title: 'Change the password',
      children: [
        PasswordField(controller: _old, label: 'Old password'),
        if (auth.hasGoogle) ...[
          const SizedBox(height: 6),
          Text(
            'Forgot it? If you just signed in with Google, leave this empty.',
            style: AppText.body(16, color: AppColors.inkSub),
          ),
        ],
        const SizedBox(height: 16),
        PasswordField(
          controller: _next,
          label: 'New password',
          hint: 'At least 6 characters',
          isNew: true,
          error: _error,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 18),
        AppButton('Save', loading: auth.loading, onTap: _save),
        const SizedBox(height: 10),
        AppButton.outline('Cancel', onTap: () => Navigator.pop(context)),
      ],
    );
  }
}

class _EmailDialog extends StatefulWidget {
  const _EmailDialog();
  @override
  State<_EmailDialog> createState() => _EmailDialogState();
}

class _EmailDialogState extends State<_EmailDialog> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    final problem = await context.read<FirebaseAuthProvider>().addEmail(
      typed: _email.text,
      password: _password.text,
    );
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
      title: UserSession.isTeacher ? 'Add an email' : "Add a grown-up's email",
      children: [
        if (_sent) ...[
          NoteBox(
            'We sent a link to ${_email.text.trim()}. Open it to finish. After '
            'that, sign in with this email. Look in the spam folder too.',
            icon: Icons.mark_email_read_rounded,
            color: AppColors.leafLight,
          ),
          const SizedBox(height: 18),
          AppButton('OK', onTap: () => Navigator.pop(context)),
        ] else ...[
          AppTextField(
            controller: _email,
            label: 'Email',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
            label: 'Your ReadFlow password',
            error: _error,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 18),
          AppButton('Send the link', loading: busy, onTap: _save),
          const SizedBox(height: 10),
          AppButton.outline('Cancel', onTap: () => Navigator.pop(context)),
        ],
      ],
    );
  }
}
