import 'package:first_app/core/theme/ds.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../shared/widgets/rf_activity_card.dart';
import '../../../shared/widgets/rf_section_title.dart';
import '../activities/fillintheblanks.dart';
import '../activities/readwithme.dart';
import '../../../core/local/user_session.dart';
import '../../../core/local/progressmanager.dart';
import '../activities/storysnippets.dart';
import '../activities/truefalse.dart';
import '../activities/wordjumble.dart';
import '../activities/flashcard.dart';
import '../activities/synonymantonymitems.dart';
import '../activities/verbhero.dart';
import '../activities/jumbledspelling.dart';
import '../activities/matchword.dart';
import '../activities/sentencefix.dart';
import '../activities/whatnext.dart';
import '../activities/punctuation.dart';
import '../activities/tonguetwister.dart';
import '../activities/wordoftheday.dart';

class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({super.key});
  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage> {
  Map<String, int> _counts = {};

  @override
  void initState() {
    super.initState();
    _loadCounts();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/signin');
      }
    });
  }

  /// Push [page] and reload completion counts when it pops, so badges
  /// reflect activity completions immediately on return.
  Future<void> _navigateTo(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) _loadCounts();
  }

  Future<void> _loadCounts() async {
    await UserProgressManager().loadResultsFromPrefs();
    if (!mounted) return;
    final pm = UserProgressManager();
    setState(() {
      _counts = {
        'Read With Me':           pm.getCompletionCount('Read With Me'),
        'Punctuation & Expression': pm.getCompletionCount('Punctuation & Expression'),
        'Tongue Twister Challenge': pm.getCompletionCount('Tongue Twister Challenge'),
        'Story Snippets':         pm.getCompletionCount('Story Snippets'),
        'True or False':          pm.getCompletionCount('True or False'),
        'What Happens Next?':     pm.getCompletionCount('What Happens Next?'),
        'Fill in the Blanks':     pm.getCompletionCount('Fill in the Blanks'),
        'Match the Word':         pm.getCompletionCount('Match the Word'),
        'Jumbled Spelling':       pm.getCompletionCount('Jumbled Spelling'),
        'Word Jumble':            pm.getCompletionCount('Word Jumble'),
        'Fix the Sentence':       pm.getCompletionCount('Fix the Sentence'),
        'Verb Hero':              pm.getCompletionCount('Verb Hero'),
        'Flashcard Explorer':     pm.getCompletionCount('Flashcard Explorer'),
        'Word of the Day':        pm.getCompletionCount('Word of the Day'),
        'Synonym & Antonym Match': pm.getCompletionCount('Synonym & Antonym Match'),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = UserSession.cefrLevel;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.ink),
            ),
          ),
        ),
        title: Column(children: [
          Text('Activities', style: AppText.head(18)),
          Text('Level $level', style: AppText.body(12, color: AppColors.inkSub)),
        ]),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AppPill(level, icon: Icons.military_tech_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          const RfSectionTitle('🗣️  Reading Fluency'),
          RfActivityCard(
            title: 'Read with Me',
            subtitle: 'Read along with a voice model in karaoke style.',
            icon: Icons.mic_none_rounded,
            color: const Color(0xFFEF5350),
            completionCount: _counts['Read With Me'] ?? 0,
            onTap: () => _navigateTo(const ReadWithMePage()),
          ),
          RfActivityCard(
            title: 'Punctuation & Expression',
            subtitle: 'Practice placing punctuation marks and hear the sentence read with tone.',
            icon: Icons.format_quote_rounded,
            color: const Color(0xFFFF8F00),
            completionCount: _counts['Punctuation & Expression'] ?? 0,
            onTap: () => _navigateTo(const PunctuationExpressionPage()),
          ),
          RfActivityCard(
            title: 'Tongue Twister Challenge',
            subtitle: 'Practice articulation and speed with fun tongue twisters.',
            icon: Icons.record_voice_over_rounded,
            color: const Color(0xFFF9A825),
            completionCount: _counts['Tongue Twister Challenge'] ?? 0,
            onTap: () => _navigateTo(const TongueTwisterChallenge()),
          ),

          const SizedBox(height: 8),
          const RfSectionTitle('🧠  Comprehension'),
          RfActivityCard(
            title: 'Story Snippets',
            subtitle: 'Listen to stories and answer "wh" questions.',
            icon: Icons.menu_book_rounded,
            color: const Color(0xFF26A69A),
            completionCount: _counts['Story Snippets'] ?? 0,
            onTap: () => _navigateTo(const StorySnippetsPage()),
          ),
          RfActivityCard(
            title: 'True or False?',
            subtitle: 'Listen and judge statements based on context.',
            icon: Icons.quiz_rounded,
            color: const Color(0xFF2EC4B6),
            completionCount: _counts['True or False'] ?? 0,
            onTap: () => _navigateTo(const TrueFalsePage()),
          ),
          RfActivityCard(
            title: 'What Happens Next?',
            subtitle: 'Predict story outcomes.',
            icon: Icons.psychology_rounded,
            color: const Color(0xFF4DB6AC),
            completionCount: _counts['What Happens Next?'] ?? 0,
            onTap: () => _navigateTo(const WhatHappensNextPage()),
          ),

          const SizedBox(height: 8),
          const RfSectionTitle('🔠  Spelling'),
          RfActivityCard(
            title: 'Fill in the Blanks',
            subtitle: 'Complete words by adding missing letters.',
            icon: Icons.edit_rounded,
            color: const Color(0xFF7E57C2),
            completionCount: _counts['Fill in the Blanks'] ?? 0,
            onTap: () => _navigateTo(SpellingGamePage(initialLevel: level)),
          ),
          RfActivityCard(
            title: 'Match the Word',
            subtitle: 'Listen to the word and choose the correct spelling from the options.',
            icon: Icons.hearing_rounded,
            color: const Color(0xFF9B5DE5),
            completionCount: _counts['Match the Word'] ?? 0,
            onTap: () => _navigateTo(const MatchTheWordPage()),
          ),
          RfActivityCard(
            title: 'Jumbled Spelling',
            subtitle: 'Drag letters into correct order.',
            icon: Icons.shuffle_rounded,
            color: const Color(0xFFAB47BC),
            completionCount: _counts['Jumbled Spelling'] ?? 0,
            onTap: () => _navigateTo(const JumbledSpellingPage()),
          ),

          const SizedBox(height: 8),
          const RfSectionTitle('🧩  Grammar + Sentence Order'),
          RfActivityCard(
            title: 'Word Jumble (Expanded)',
            subtitle: 'Rearrange longer sentences under a time limit.',
            icon: Icons.timer_rounded,
            color: const Color(0xFFFFA726),
            completionCount: _counts['Word Jumble'] ?? 0,
            onTap: () => _navigateTo(const WordJumbleExpandedPage()),
          ),
          RfActivityCard(
            title: 'Fix the Sentence',
            subtitle: 'Spot and correct the grammar or spelling mistakes.',
            icon: Icons.build_rounded,
            color: const Color(0xFFFFB74D),
            completionCount: _counts['Fix the Sentence'] ?? 0,
            onTap: () => _navigateTo(const FixTheSentencePage()),
          ),
          RfActivityCard(
            title: 'Verb Hero',
            subtitle: 'Pick the correct verb form under different tenses.',
            icon: Icons.fitness_center_rounded,
            color: const Color(0xFFFFCC80),
            completionCount: _counts['Verb Hero'] ?? 0,
            onTap: () => _navigateTo(const VerbHeroPage()),
          ),

          const SizedBox(height: 8),
          const RfSectionTitle('📚  Vocabulary'),
          RfActivityCard(
            title: 'Flashcard Explorer',
            subtitle: 'Learn new words with images and audio.',
            icon: Icons.view_carousel_rounded,
            color: const Color(0xFF66BB6A),
            completionCount: _counts['Flashcard Explorer'] ?? 0,
            onTap: () => _navigateTo(const FlashcardExplorer()),
          ),
          RfActivityCard(
            title: 'Word of the Day',
            subtitle: 'One daily word with examples and a quiz.',
            icon: Icons.today_rounded,
            color: const Color(0xFF4CAF50),
            completionCount: _counts['Word of the Day'] ?? 0,
            onTap: () => _navigateTo(const WordOfTheDayPage()),
          ),
          RfActivityCard(
            title: 'Synonym / Antonym Match',
            subtitle: 'Match words to meanings or opposites.',
            icon: Icons.compare_arrows_rounded,
            color: const Color(0xFF81C784),
            completionCount: _counts['Synonym & Antonym Match'] ?? 0,
            onTap: () => _navigateTo(const SynAntMatchPage()),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}
