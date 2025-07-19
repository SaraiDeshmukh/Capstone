import 'package:first_app/features/activity/activities/wordoftheday.dart';
import 'package:flutter/material.dart';
import '../activities/fillintheblanks.dart';
import '../activities/readwithme.dart';
import '../../../core/local/user_session.dart';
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
import 'package:google_fonts/google_fonts.dart';

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final level = UserSession.cefrLevel;

    return Scaffold(
      backgroundColor: const Color(0xFFA0E7E5),
      appBar: AppBar(
        title: Text(
          'Activities',
          style: GoogleFonts.leagueSpartan(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xFFC77DFF),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('🗣️ Reading Fluency'),
          _activityCard(
            context,
            'Read with Me',
            'Read along with a voice model in karaoke style.',
            icon: Icons.mic_none,
            color: const Color.fromARGB(255, 250, 53, 53),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReadWithMePage()),
              );
            },
          ),
          _activityCard(
            context,
            'Punctuation & Expression',
            'Practice placing punctuation marks and hear the sentence read with tone.',
            icon: Icons.format_quote,
            color: const Color.fromARGB(255, 243, 162, 13),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PunctuationExpressionPage(),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Tongue Twister Challenge',
            'Practice articulation and speed with fun tongue twisters.',
            icon: Icons.record_voice_over,
            color: const Color.fromARGB(255, 240, 238, 120),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TongueTwisterChallenge(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _sectionTitle('🧠 Comprehension'),
          _activityCard(
            context,
            'Story Snippets',
            'Listen to stories and answer "wh" questions.',
            icon: Icons.book,
            color: const Color(0xFF80CBC4),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StorySnippetsPage()),
              );
            },
          ),
          _activityCard(
            context,
            'True or False?',
            'Listen and judge statements based on context.',
            icon: Icons.quiz,
            color: const Color(0xFFA0E7E5),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TrueFalsePage()),
              );
            },
          ),
          _activityCard(
            context,
            'What Happens Next?',
            'Predict story outcomes.',
            icon: Icons.psychology,
            color: const Color(0xFFC0F4F2),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WhatHappensNextPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _sectionTitle('🔠 Spelling'),
          _activityCard(
            context,
            'Fill in the Blanks',
            'Complete words by adding missing letters.',
            icon: Icons.edit,
            color: const Color(0xFFB39DDB),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SpellingGamePage(initialLevel: level),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Match the Word',
            'Listen to the word and choose the correct spelling from the options.',
            icon: Icons.hearing,
            color: const Color(0xFFC77DFF),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MatchTheWordPage(),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Jumbled Spelling',
            'Drag letters into correct order.',
            icon: Icons.shuffle,
            color: const Color(0xFFD1C4E9),
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const JumbledSpellingPage(),
                  ),
                ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('🧩 Grammar + Sentence Order'),
          _activityCard(
            context,
            'Word Jumble (Expanded)',
            'Rearrange longer sentences under a time limit.',
            icon: Icons.timer,
            color: const Color(0xFFFFCC80),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WordJumbleExpandedPage(),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Fix the Sentence',
            'Spot and correct the grammar or spelling mistakes in each sentence.',
            icon: Icons.build,
            color: const Color(0xFFFFE0B2),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FixTheSentencePage(),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Verb Hero',
            'Pick the correct verb form under different tenses.',
            icon: Icons.fitness_center,
            color: const Color(0xFFFFF3E0),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VerbHeroPage()),
              );
            },
          ),
          const SizedBox(height: 16),
          _sectionTitle('📚 Vocabulary'),
          _activityCard(
            context,
            'Flashcard Explorer',
            'Learn new words with images and audio.',
            icon: Icons.view_carousel,
            color: const Color(0xFFA5D6A7),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FlashcardExplorer(),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Word of the Day',
            'One daily word with examples and a quiz.',
            icon: Icons.today,
            color: const Color(0xFFC8E6C9),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WordOfTheDayPage(),
                ),
              );
            },
          ),
          _activityCard(
            context,
            'Synonym/Antonym Match',
            'Match words to meanings or opposites.',
            icon: Icons.compare_arrows,
            color: const Color(0xFFE8F5E8),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SynAntMatchPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Container(
    margin: const EdgeInsets.only(top: 8, bottom: 16),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFC77DFF), Color(0xFF9B59B6)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      borderRadius: BorderRadius.circular(25),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Text(
      title,
      style: GoogleFonts.leagueSpartan(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    ),
  );

  Widget _activityCard(
    BuildContext context,
    String title,
    String subtitle, {
    VoidCallback? onTap,
    IconData? icon,
    required color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.leagueSpartan(
                          fontSize: 20,
                          fontWeight: FontWeight.normal,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: const Color.fromARGB(
                            255,
                            71,
                            71,
                            71,
                          ).withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
