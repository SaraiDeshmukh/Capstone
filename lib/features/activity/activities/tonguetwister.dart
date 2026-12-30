import 'package:flutter/material.dart';

import '../../../data/flo_lines.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/speak_aloud.dart';

class TongueTwisterChallenge extends StatefulWidget {
  const TongueTwisterChallenge({super.key});

  @override
  State<TongueTwisterChallenge> createState() => _TongueTwisterChallengeState();
}

class _TongueTwisterChallengeState extends State<TongueTwisterChallenge> {
  final _pace = ReadingPace();

  @override
  Widget build(BuildContext context) => ActivityShell<TongueTwister>(
    info: Activities.tongueTwisters,
    pool: tongueTwisters,
    levelOf: (q) => q.level,
    idOf: (q) => q.text,
    wpm: () => _pace.wordsPerMinute,
    question:
        (_, q, round) => SpeakAloudQuestion(
          text: q.text,
          round: round,
          pace: _pace,
          // Tangled tongues are part of the fun, so three words in four is fine.
          passAt: 0.75,
          instruction: FloLines.listenThenSay,
          prompt: 'Tap the mic and say the twister.',
          praise:
              (seconds) =>
                  seconds < 2
                      ? 'Wow, that was fast!'
                      : 'You said it in $seconds seconds. Can you go even faster?',
        ),
  );
}
