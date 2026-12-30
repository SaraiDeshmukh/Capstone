import 'package:flutter/material.dart';

import '../../../core/local/progressmanager.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/utils/links.dart';
import '../../../core/widgets/picture.dart';
import '../../activity/activity_info.dart';

/// Guidance and tools shown around the student list on the teacher's page.
/// Everything here is plain UI: data comes in through constructors.

/// The message a teacher can paste into WhatsApp, email or a class group.
String classInviteMessage(String code) => '''
Join our class on ReadFlow, a free reading app!

1. Open $appUrl in Chrome, Edge or Safari
2. Make an account for "A child", or sign in
3. On the home page, tap "Join your class"
4. Type this class code: $code''';

// ─── Class code ───────────────────────────────────────────────────────────────

class ClassCodeCard extends StatelessWidget {
  const ClassCodeCard({super.key, required this.code, required this.onCopy});
  final String code;

  /// Copies the given text and confirms it to the teacher.
  final void Function(String text, String confirmation) onCopy;

  @override
  Widget build(BuildContext context) {
    final message = classInviteMessage(code);
    return AppCard(
      color: AppColors.sun,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Picture('ui_school', size: 48),
              const SizedBox(width: 12),
              Expanded(child: Text('Your class code', style: AppText.head(24))),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label: 'Class code ${code.split('').join(' ')}',
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, letter) in code.split('').indexed) ...[
                    // A gap in the middle makes it easier to read out.
                    if (i == code.length ~/ 2) const SizedBox(width: 14),
                    Container(
                      width: 50,
                      height: 62,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.ink, width: 2),
                        boxShadow: AppShadows.pop,
                      ),
                      child: Text(letter, style: AppText.head(34, height: 1)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Children type this code once to join your class.',
            textAlign: TextAlign.center,
            style: AppText.fine(16, color: AppColors.ink),
          ),
          const SizedBox(height: 14),
          AppButton(
            'Copy an invitation',
            icon: Icons.content_copy_rounded,
            onTap:
                () => onCopy(
                  message,
                  'Invitation copied. Paste it into your class group.',
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppButton.outline(
                  'WhatsApp',
                  icon: Icons.chat_rounded,
                  onTap:
                      () => openLink(
                        'https://wa.me/?text=${Uri.encodeComponent(message)}',
                      ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton.outline(
                  'Code only',
                  icon: Icons.copy_rounded,
                  onTap: () => onCopy(code, 'Class code copied.'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Getting started ──────────────────────────────────────────────────────────

class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({super.key});

  static const _steps = [
    (
      'Invite your students',
      AppColors.sun,
      'Copy the invitation, or write the class code on the board.',
    ),
    (
      'Students join',
      AppColors.leaf,
      'Each child makes an account, taps “Join your class” on the home page '
          'and types the code. They show up here straight away.',
    ),
    (
      'Find their level',
      AppColors.sky,
      'Ask them to tap “Find my level”. It takes about 8 minutes and works '
          'best with a microphone. Until then, they can play one round of '
          'each game.',
    ),
    (
      'Follow their progress',
      AppColors.salmon,
      'Tap a child to see their skills, scores and reading speed.',
    ),
  ];

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Set up your class', style: AppText.head(24)),
        const SizedBox(height: 4),
        Text('No students yet. Here is how to start.', style: AppText.fine(16)),
        const SizedBox(height: 16),
        for (final (i, (title, color, text)) in _steps.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  child: Text('${i + 1}', style: AppText.head(19, height: 1)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.head(19)),
                      Text(text, style: AppText.fine(16)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

// ─── The class at a glance ────────────────────────────────────────────────────

class ClassOverview extends StatelessWidget {
  const ClassOverview({
    super.key,
    required this.levels,
    required this.lastSeen,
    required this.now,
  });

  /// CEFR level of each student.
  final List<String> levels;

  /// When each student last opened ReadFlow; null if never recorded.
  final List<DateTime?> lastSeen;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final weekAgo = now.subtract(const Duration(days: 7));
    final active =
        lastSeen.where((d) => d != null && d.isAfter(weekAgo)).length;
    final counts = {
      for (final level in kLevels)
        level: levels.where((l) => l == level).length,
    };
    final most = counts.values.fold(1, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EqualRow(
          gap: 10,
          children: [
            _tile(
              levels.length,
              levels.length == 1 ? 'student' : 'students',
              AppColors.skyLight,
            ),
            _tile(active, 'here this week', AppColors.leafLight),
            _tile(
              levels.length - active,
              'away for a week',
              AppColors.orangeLight,
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Reading levels', style: AppText.head(20)),
              const SizedBox(height: 10),
              for (final MapEntry(key: level, value: count) in counts.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 34,
                        child: Text(
                          level,
                          style: AppText.fine(
                            16,
                            color: AppColors.ink,
                            w: FontWeight.w800,
                          ),
                        ),
                      ),
                      Expanded(
                        child: AppProgressBar(
                          fraction: count / most,
                          color: levelColor(level),
                          height: 18,
                        ),
                      ),
                      SizedBox(
                        width: 34,
                        child: Text(
                          '$count',
                          textAlign: TextAlign.end,
                          style: AppText.fine(
                            16,
                            color: AppColors.ink,
                            w: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(int value, String label, Color color) => PopBox(
    color: color,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: Column(
      children: [
        Text('$value', style: AppText.head(34)),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.fine(15, color: AppColors.ink, height: 1.2),
        ),
      ],
    ),
  );
}

// ─── Teaching tools ───────────────────────────────────────────────────────────

class TeachingTools extends StatelessWidget {
  const TeachingTools({
    super.key,
    required this.onActivities,
    required this.onSettings,
  });
  final VoidCallback onActivities;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _tool(
        'badge_puzzle',
        AppColors.leaf,
        'Try the activities',
        'Play all 15 games yourself first',
        onActivities,
      ),
      const SizedBox(height: 10),
      _tool(
        'ui_bulb',
        AppColors.sun,
        'How ReadFlow works',
        'The method, the research and our PlayLabs sessions',
        () => openLink(howItWorksUrl),
        icon: Icons.open_in_new_rounded,
      ),
      const SizedBox(height: 10),
      _tool(
        'ui_key',
        AppColors.lilac,
        'Settings',
        'Your account, easier letters and signing out',
        onSettings,
      ),
    ],
  );

  Widget _tool(
    String picture,
    Color color,
    String title,
    String text,
    VoidCallback onTap, {
    IconData icon = Icons.chevron_right_rounded,
  }) => AppCard(
    color: color,
    label: '$title. $text',
    padding: const EdgeInsets.all(12),
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: Picture(picture, size: 42),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.head(20)),
              Text(text, style: AppText.fine(15, color: AppColors.ink)),
            ],
          ),
        ),
        Icon(icon, size: 26, color: AppColors.ink),
      ],
    ),
  );
}

// ─── Help ─────────────────────────────────────────────────────────────────────

class EducatorHelp extends StatelessWidget {
  const EducatorHelp({super.key});

  static final _topics = [
    (
      "A child's code doesn't work",
      'Codes have 6 characters and never use the digits 0 or 1. Check that '
          'all six are typed, or send the invitation so the code can be '
          'copied.',
    ),
    (
      'How does a child leave my class?',
      'On their own home page they tap “Leave the class”. Their progress is '
          'kept, but you stop seeing updates.',
    ),
    (
      'What do the levels mean?',
      'Children see Level 1 to Level 6. These are the CEFR levels: A1 is '
          'beginner, A2 elementary, B1 intermediate, B2 upper intermediate, '
          'C1 advanced and C2 mastery. A child moves up when all five skills '
          'reach 80%, counting the last five rounds of each skill.',
    ),
    ('Which games build which skill?', _gamesBySkill()),
    (
      'Speaking games in the classroom',
      'Use Chrome, Edge or Safari with an internet connection, and tap '
          '“Allow” when asked for the microphone. Seat speakers apart or use '
          'headsets, so that one voice is not picked up by the next device.',
    ),
  ];

  static String _gamesBySkill() => [
    for (final skill in SkillCategory.values)
      '${skill.savedName}: '
          '${[for (final a in Activities.all)
            if (a.skill == skill) a.title].join(', ')}.',
  ].join(' ');

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (question, answer) in _topics) ...[
        _Topic(question, answer),
        const SizedBox(height: 10),
      ],
    ],
  );
}

class _Topic extends StatefulWidget {
  const _Topic(this.question, this.answer);
  final String question;
  final String answer;

  @override
  State<_Topic> createState() => _TopicState();
}

class _TopicState extends State<_Topic> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    radius: AppRadius.md,
    onTap: () => setState(() => _open = !_open),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(widget.question, style: AppText.head(18))),
            Icon(_open ? Icons.remove_rounded : Icons.add_rounded, size: 28),
          ],
        ),
        if (_open) ...[
          const SizedBox(height: 8),
          Text(widget.answer, style: AppText.fine(16, color: AppColors.ink)),
        ],
      ],
    ),
  );
}
