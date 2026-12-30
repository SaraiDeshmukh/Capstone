import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/services/speaker.dart';
import '../../../core/theme/ds.dart';
import '../../../core/theme/levels.dart';
import '../../../core/widgets/picture.dart';
import '../../../data/model/cefr_data.dart';
import '../shell/activity_shell.dart';
import '../shell/question_parts.dart';

/// Ten picture cards to flip, then a quiz about the same ten words.
class FlashcardExplorer extends StatelessWidget {
  const FlashcardExplorer({super.key});

  @override
  Widget build(BuildContext context) => ActivityShell<Flashcard>(
    info: Activities.flashcards,
    pool: flashcards,
    levelOf: (q) => q.level,
    idOf: (q) => q.word,
    beforeQuestions: (_, items, start) => _CardDeck(items, onQuiz: start),
    sayAloud:
        (q) =>
            _QuizQuestion.usesPicture(q)
                ? 'What is this?'
                : 'Which word means: ${q.definition}?',
    question: (_, q, round) => _QuizQuestion(q, round),
  );
}

// ─── The cards ────────────────────────────────────────────────────────────────

class _CardDeck extends StatefulWidget {
  const _CardDeck(this.cards, {required this.onQuiz});
  final List<Flashcard> cards;
  final VoidCallback onQuiz;

  @override
  State<_CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<_CardDeck> {
  int _index = 0;
  bool _back = false;

  Flashcard get _card => widget.cards[_index];

  void _go(int by) {
    Speaker.instance.stop();
    setState(() {
      _index += by;
      _back = false;
    });
  }

  void _flip() {
    setState(() => _back = !_back);
    Speaker.instance.say(
      _back ? '${_card.definition}. ${_card.example}' : _card.word,
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == widget.cards.length - 1;
    return PageScroll(
      max: 560,
      children: [
        Text(
          'Word ${_index + 1} of ${widget.cards.length}',
          textAlign: TextAlign.center,
          style: AppText.body(17, w: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        AppProgressBar(
          fraction: (_index + 1) / widget.cards.length,
          color: AppColors.sun,
        ),
        const SizedBox(height: 16),
        _FlipCard(
          key: ValueKey(_index),
          back: _back,
          onTap: _flip,
          frontChild: _front(),
          backChild: _behind(),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: AppButton.outline(
                'Back',
                icon: Icons.arrow_back_rounded,
                onTap: _index == 0 ? null : () => _go(-1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child:
                  last
                      ? AppButton(
                        'Quiz time!',
                        icon: Icons.star_rounded,
                        color: AppColors.leafDeep,
                        onTap: widget.onQuiz,
                      )
                      : AppButton(
                        'Next word',
                        icon: Icons.arrow_forward_rounded,
                        onTap: () => _go(1),
                      ),
            ),
          ],
        ),
        if (!last)
          Center(
            child: AppTextButton(
              'Go straight to the quiz',
              onTap: widget.onQuiz,
            ),
          ),
      ],
    );
  }

  Widget _front() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Picture(_card.word, size: 176),
      const SizedBox(height: 10),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(_card.word, style: AppText.head(44)),
      ),
      const SizedBox(height: 14),
      SpeakButton(_card.word, size: 56),
      const SizedBox(height: 12),
      Text(
        'Tap the card to flip it',
        style: AppText.body(16, color: AppColors.inkSub),
      ),
    ],
  );

  Widget _behind() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(_card.word, style: AppText.head(28)),
      const SizedBox(height: 14),
      Text(
        _card.definition,
        textAlign: TextAlign.center,
        style: AppText.body(23, w: FontWeight.w800, height: 1.35),
      ),
      const SizedBox(height: 18),
      Text(
        '“${_card.example}”',
        textAlign: TextAlign.center,
        style: AppText.body(20),
      ),
      const SizedBox(height: 18),
      SpeakButton('${_card.definition}. ${_card.example}', size: 56),
    ],
  );
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.back,
    required this.onTap,
    required this.frontChild,
    required this.backChild,
  });
  final bool back;
  final VoidCallback onTap;
  final Widget frontChild;
  final Widget backChild;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Flip the card',
    child: GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: back ? 1 : 0),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOut,
          builder: (_, t, __) {
            final showBack = t > 0.5;
            return Transform(
              alignment: Alignment.center,
              transform:
                  Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    // The second half turns from the other side, so the text
                    // on the back is never mirrored.
                    ..rotateY((showBack ? t - 1 : t) * pi),
              child: AppCard(
                color: showBack ? AppColors.sunLight : AppColors.surface,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 340),
                  child: Center(child: showBack ? backChild : frontChild),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

// ─── The quiz ─────────────────────────────────────────────────────────────────

class _QuizQuestion extends StatefulWidget {
  const _QuizQuestion(this.card, this.round);
  final Flashcard card;
  final Round round;

  /// Beginners name a picture. Later on, the meaning is the question.
  static bool usesPicture(Flashcard card) =>
      isEasyLevel(card.level) && Picture.exists(card.word);

  @override
  State<_QuizQuestion> createState() => _QuizQuestionState();
}

class _QuizQuestionState extends State<_QuizQuestion> {
  late final List<String> _options = [
    widget.card.word,
    ...(flashcards
            .where((c) => c.level == widget.card.level && c != widget.card)
            .map((c) => c.word)
            .toList()
          ..shuffle())
        .take(3),
  ];

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final picture = _QuizQuestion.usesPicture(card);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionCard(
          instruction: picture ? 'What is this?' : 'Which word means this?',
          say:
              picture
                  ? 'What is this?'
                  : 'Which word means: ${card.definition}?',
          color: picture ? AppColors.surface : AppColors.sunLight,
          child:
              picture
                  ? Center(child: Picture(card.word, size: 170))
                  : Text(
                    card.definition,
                    style: AppText.passage(24, w: FontWeight.w800),
                  ),
        ),
        const SizedBox(height: 16),
        Choices(
          options: _options,
          answer: card.word,
          round: widget.round,
          say: '${card.word}. ${card.definition}',
          review: '${card.word}: ${card.definition}',
        ),
      ],
    );
  }
}
