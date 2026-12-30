import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/local/user_session.dart';
import '../../../core/services/class_code_service.dart';
import '../../../core/theme/ds.dart';
import '../../../core/widgets/picture.dart';

/// Joins a teacher's class, or shows the class a child is in.
class ClassCard extends StatelessWidget {
  const ClassCard({super.key});

  Future<void> _leave(BuildContext context) async {
    final uid = UserSession.uid;
    if (uid == null) return;
    final yes = await askYesNo(
      context,
      title: 'Leave this class?',
      message:
          'Your stars and badges stay with you, but your teacher will '
          'not see how you are doing any more.',
      yes: 'Leave the class',
      no: 'Stay',
    );
    if (!yes) return;
    try {
      await ClassCodeService.leaveClass(uid);
      UserSession.setClassCodeLocal(null);
    } catch (e) {
      debugPrint('leaveClass: $e');
      if (context.mounted) {
        showNote(context, 'That did not work. Check your internet connection.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<UserSession>();
    final code = UserSession.classCode;
    if (code == null || code.isEmpty) {
      return AppCard(
        label: 'Join your class',
        onTap:
            () => showDialog(
              context: context,
              builder: (_) => const _JoinClassDialog(),
            ),
        child: Row(
          children: [
            const Picture('ui_school', size: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Join your class', style: AppText.head(20)),
                  Text(
                    'Got a code from your teacher? Tap here.',
                    style: AppText.body(16, color: AppColors.inkSub),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 30),
          ],
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Picture('ui_school', size: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('You are in a class', style: AppText.head(20)),
                    Text('Class code: $code', style: AppText.body(17)),
                  ],
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: AppTextButton(
              'Leave the class',
              onTap: () => _leave(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _JoinClassDialog extends StatefulWidget {
  const _JoinClassDialog();
  @override
  State<_JoinClassDialog> createState() => _JoinClassDialogState();
}

class _JoinClassDialogState extends State<_JoinClassDialog> {
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final code = _code.text.trim().toUpperCase();
    final uid = UserSession.uid;
    if (uid == null) return;
    if (code.length != 6) {
      setState(() => _error = 'A class code has 6 letters and numbers.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = await ClassCodeService.joinClass(uid, code);
      if (!mounted) return;
      if (ok) {
        UserSession.setClassCodeLocal(code);
        Navigator.pop(context);
        showNote(context, 'Hooray! You are in the class now.');
        return;
      }
      setState(
        () =>
            _error =
                "There is no class with this code. Check it with your teacher.",
      );
    } catch (e) {
      debugPrint('joinClass: $e');
      if (!mounted) return;
      setState(
        () => _error = 'That did not work. Check your internet connection.',
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => AppDialog(
    title: 'Join your class',
    children: [
      Text('Type the code your teacher gave you.', style: AppText.body(17)),
      const SizedBox(height: 16),
      AppTextField(
        controller: _code,
        label: 'Class code',
        hint: 'ABC234',
        maxLength: 6,
        autofocus: true,
        capitalization: TextCapitalization.characters,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
          TextInputFormatter.withFunction(
            (_, typed) => typed.copyWith(text: typed.text.toUpperCase()),
          ),
        ],
        error: _error,
        onSubmitted: (_) => _join(),
      ),
      const SizedBox(height: 18),
      AppButton('Join', loading: _busy, onTap: _join),
      const SizedBox(height: 10),
      AppButton.outline('Not now', onTap: () => Navigator.pop(context)),
    ],
  );
}
