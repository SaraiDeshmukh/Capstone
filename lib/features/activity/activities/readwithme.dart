import 'package:flutter/material.dart';

import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/speak_aloud.dart';

class ReadWithMePage extends StatefulWidget {
  const ReadWithMePage({super.key});

  @override
  State<ReadWithMePage> createState() => _ReadWithMePageState();
}

class _ReadWithMePageState extends State<ReadWithMePage> {
  final _pace = ReadingPace();

  @override
  Widget build(BuildContext context) => ActivityShell<CEFRActivity>(
    info: Activities.readWithMe,
    pool: cefrActivities,
    levelOf: (q) => q.level,
    idOf: (q) => q.passage,
    wpm: () => _pace.wordsPerMinute,
    question:
        (_, q, round) => SpeakAloudQuestion(
          text: q.passage,
          round: round,
          pace: _pace,
          passAt: 0.95,
          instruction: 'Listen first. Then read it out loud!',
          prompt: 'Your turn! Tap the mic, then read.',
          praise: (_) => 'I heard every word!',
          useWhisper: true,
          coach: true,
        ),
  );
}
