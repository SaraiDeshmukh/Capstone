import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../core/widgets/flo.dart';

/// The frame of the sign-in and sign-up pages.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.children,
    this.eyes = FloEyes.happy,
  });
  final String title;
  final FloEyes eyes;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.pageBg,
    appBar: PageHeader(
      'ReadFlow',
      onBack:
          () =>
              Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false),
    ),
    body: PageScroll(
      max: 460,
      children: [
        Center(child: ExcludeSemantics(child: Flo(size: 120, eyes: eyes))),
        const SizedBox(height: 6),
        Text(title, textAlign: TextAlign.center, style: AppText.head(32)),
        const SizedBox(height: 18),
        ...children,
      ],
    ),
  );
}

/// A password box with a button to show what was typed.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hint,
    this.error,
    this.isNew = false,
    this.onSubmitted,
    this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? error;
  final bool isNew;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: widget.controller,
    label: widget.label,
    hint: widget.hint,
    error: widget.error,
    icon: Icons.lock_outline_rounded,
    obscure: _hidden,
    onSubmitted: widget.onSubmitted,
    onChanged: widget.onChanged,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    suffixIcon: IconButton(
      tooltip: _hidden ? 'Show the password' : 'Hide the password',
      icon: Icon(
        _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: AppColors.inkSub,
      ),
      onPressed: () => setState(() => _hidden = !_hidden),
    ),
  );
}

class GoogleButton extends StatelessWidget {
  const GoogleButton(this.text, {super.key, required this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: text,
    builder:
        (_, pressed) => PopBox(
          pressed: pressed,
          radius: AppRadius.md,
          minHeight: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(
                dimension: 24,
                child: CustomPaint(painter: _GooglePainter()),
              ),
              const SizedBox(width: 12),
              Flexible(child: Text(text, style: AppText.head(18))),
            ],
          ),
        ),
  );
}

/// The four-colour G that Google asks sign-in buttons to show.
class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Rect.fromLTWH(s * .1, s * .1, s * .8, s * .8);
    void arc(double from, double sweep, Color color) => canvas.drawArc(
      rect,
      from,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .2,
    );
    arc(-2.62, 1.84, const Color(0xFFEA4335));
    arc(2.62, 1.05, const Color(0xFFFBBC05));
    arc(0.79, 1.84, const Color(0xFF34A853));
    arc(-0.05, 0.86, const Color(0xFF4285F4));
    canvas.drawRect(
      Rect.fromLTWH(s * .5, s * .4, s * .5, s * .2),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_GooglePainter old) => false;
}

/// A line with "or" in the middle.
class OrLine extends StatelessWidget {
  const OrLine({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        const Expanded(child: Divider(color: AppColors.inkMuted)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or', style: AppText.body(16, color: AppColors.inkSub)),
        ),
        const Expanded(child: Divider(color: AppColors.inkMuted)),
      ],
    ),
  );
}

/// Asks someone new whether they learn or teach. Null if they close it.
Future<bool?> askIfTeacher(BuildContext context) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder:
      (context) => AppDialog(
        title: 'Welcome to ReadFlow!',
        children: [
          Text('Who is this account for?', style: AppText.body(18)),
          const SizedBox(height: 16),
          RolePicker(onPicked: (teacher) => Navigator.pop(context, teacher)),
        ],
      ),
);

/// Two big cards: a child who learns, or a teacher.
class RolePicker extends StatelessWidget {
  const RolePicker({super.key, this.teacher, required this.onPicked});

  /// The current choice, if there is one.
  final bool? teacher;
  final ValueChanged<bool> onPicked;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: _card(false, 'A child', Icons.auto_stories_rounded)),
      const SizedBox(width: 12),
      Expanded(child: _card(true, 'A teacher', Icons.school_rounded)),
    ],
  );

  Widget _card(bool value, String text, IconData icon) => Pressable(
    label: text,
    selected: teacher == value,
    onTap: () => onPicked(value),
    builder:
        (_, pressed) => PopBox(
          pressed: pressed,
          radius: AppRadius.md,
          color:
              teacher == value
                  ? (value ? AppColors.sky : AppColors.sun)
                  : AppColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            children: [
              Icon(icon, size: 36, color: AppColors.ink),
              const SizedBox(height: 4),
              Text(
                text,
                textAlign: TextAlign.center,
                style: AppText.body(18, w: FontWeight.w800),
              ),
            ],
          ),
        ),
  );
}
