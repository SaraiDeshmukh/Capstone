import 'package:flutter/material.dart';

import '../../../core/theme/ds.dart';
import '../../../core/utils/links.dart';

/// Guidance and tools shown around the student list on the educator dashboard.
/// Everything here is plain UI: data comes in through constructors.

/// The message a teacher can paste into WhatsApp, email or a class group.
String classInviteMessage(String code) => '''
Join our class on ReadFlow, a free reading app!

1. Open $appUrl in Chrome, Edge or Safari
2. Create a Student account, or sign in
3. On your dashboard, tap "Join a Class"
4. Enter this class code: $code''';

// ─────────────────────────────────────────────────────────────────────────────
// Invite buttons (sit inside the class-code card)
// ─────────────────────────────────────────────────────────────────────────────

class InviteButtons extends StatelessWidget {
  const InviteButtons({super.key, required this.code, required this.onCopy});

  final String code;

  /// Copies the given text and confirms it to the teacher.
  final void Function(String text, String confirmation) onCopy;

  @override
  Widget build(BuildContext context) {
    final message = classInviteMessage(code);
    return Wrap(spacing: 10, runSpacing: 10, children: [
      _button(Icons.content_copy_rounded, 'Copy invite message',
          () => onCopy(message, 'Invite message copied. Paste it to your class.')),
      _button(Icons.chat_rounded, 'Share on WhatsApp',
          () => openLink('https://wa.me/?text=${Uri.encodeComponent(message)}')),
    ]);
  }

  Widget _button(IconData icon, String label, VoidCallback onTap) =>
      ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(label,
            style: AppText.body(14, color: AppColors.ink, w: FontWeight.w700)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.ink,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: const StadiumBorder(),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Getting started
// ─────────────────────────────────────────────────────────────────────────────

class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({super.key});

  static const _steps = [
    ('Invite your students',
        'Send the invite message, or write the class code on the board.'),
    ('Students join',
        'Each student creates a Student account, taps “Join a Class” on their '
            'dashboard and enters the code. They appear below straight away.'),
    ('Find their level',
        'Ask them to tap “Take CEFR Assessment”. It takes about 8 minutes and '
            'needs a microphone.'),
    ('Follow their progress',
        'Tap a student to see recent activities and accuracy, then “Full '
            'Report” for charts by skill.'),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.lg,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Set up your class', style: AppText.head(17)),
        const SizedBox(height: 14),
        for (final (i, step) in _steps.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 28, height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.sun,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: Text('${i + 1}',
                    style: AppText.body(13, w: FontWeight.w800, height: 1)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.$1,
                          style: AppText.body(15, w: FontWeight.w700)),
                      Text(step.$2,
                          style: AppText.body(14, color: AppColors.inkSub)),
                    ]),
              ),
            ]),
          ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Class overview
// ─────────────────────────────────────────────────────────────────────────────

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
    final active = lastSeen.where((d) => d != null && d.isAfter(weekAgo)).length;
    final counts = <String, int>{};
    for (final level in levels) {
      counts[level] = (counts[level] ?? 0) + 1;
    }
    final spread = (counts.keys.toList()..sort())
        .map((level) => '$level: ${counts[level]}')
        .join('   ');

    return AppCard(
      radius: AppRadius.lg,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _number(levels.length, levels.length == 1 ? 'student' : 'students'),
          _number(active, 'active this week'),
          _number(levels.length - active, 'not seen for 7+ days'),
        ]),
        const SizedBox(height: 14),
        Text('Reading levels', style: AppText.body(13, color: AppColors.inkSub)),
        Text(spread, style: AppText.body(15, w: FontWeight.w700)),
      ]),
    );
  }

  Widget _number(int value, String label) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$value', style: AppText.head(26)),
          const SizedBox(height: 2),
          Text(label,
              style: AppText.body(13, color: AppColors.inkSub, height: 1.3)),
        ]),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Teaching tools
// ─────────────────────────────────────────────────────────────────────────────

class TeachingTools extends StatelessWidget {
  const TeachingTools({
    super.key,
    required this.onActivities,
    required this.onSettings,
  });

  final VoidCallback onActivities;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.lg,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        type: MaterialType.transparency,
        child: Column(children: [
          _tool(Icons.gamepad_rounded, 'Preview the activities',
              'Try all 15 activities before you assign them', onActivities),
          const Divider(height: 1, color: AppColors.borderLight),
          _tool(Icons.lightbulb_outline_rounded, 'How ReadFlow works',
              'The method, the research and our PlayLabs sessions',
              () => openLink(howItWorksUrl),
              trailing: Icons.open_in_new_rounded),
          const Divider(height: 1, color: AppColors.borderLight),
          _tool(Icons.settings_rounded, 'Settings and sign out',
              'Your account and dyslexia-friendly mode', onSettings),
        ]),
      ),
    );
  }

  Widget _tool(IconData icon, String title, String subtitle, VoidCallback onTap,
          {IconData trailing = Icons.chevron_right_rounded}) =>
      ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.ink),
        title: Text(title, style: AppText.body(15, w: FontWeight.w700)),
        subtitle:
            Text(subtitle, style: AppText.body(13, color: AppColors.inkSub)),
        trailing: Icon(trailing, color: AppColors.inkSub, size: 20),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Help
// ─────────────────────────────────────────────────────────────────────────────

class EducatorHelp extends StatelessWidget {
  const EducatorHelp({super.key});

  static const _topics = [
    ("A student's code doesn't work",
        'Codes have 6 characters and never use the digits 0 or 1. Ask the '
            'student to check that they typed all six, or send the invite '
            'message so they can copy it.'),
    ('How does a student leave my class?',
        'On their own dashboard they tap “Leave” on the class card. Their '
            'progress is kept, but you stop seeing updates.'),
    ('What do the levels mean?',
        'Levels follow the CEFR scale: A1 is beginner, A2 elementary, B1 '
            'intermediate, B2 upper intermediate, C1 advanced and C2 mastery. '
            'A student moves up after reaching 80% in all five skills.'),
    ('Which activities build which skill?',
        'Reading fluency: Read with Me, Tongue Twister, Punctuation. '
            'Comprehension: Story Snippets, True or False, What Happens Next. '
            'Vocabulary: Flashcards, Word of the Day, Synonyms and Antonyms. '
            'Spelling: Fill in the Blanks, Match the Word, Jumbled Spelling. '
            'Grammar: Word Jumble, Fix the Sentence, Verb Hero.'),
    ('Speaking activities in the classroom',
        'Use Chrome, Edge or Safari with an internet connection, and tap '
            '“Allow” when asked for the microphone. Seat speakers apart or use '
            'headsets, so one child’s voice is not picked up by another’s device.'),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.lg,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        type: MaterialType.transparency,
        child: Column(children: [
          for (final (question, answer) in _topics)
            ExpansionTile(
              shape: const Border(),
              iconColor: AppColors.ink,
              collapsedIconColor: AppColors.ink,
              title: Text(question, style: AppText.body(15, w: FontWeight.w700)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(answer, style: AppText.body(14, color: AppColors.inkSub)),
              ],
            ),
        ]),
      ),
    );
  }
}
