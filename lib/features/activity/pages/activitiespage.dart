import 'package:first_app/wordoftheday.dart';
import 'package:flutter/material.dart';
import '../../../fillintheblanks.dart';
import '../../../readwithme.dart';
import '../../../core/local/user_session.dart';
import '../../../storysnippets.dart';
import '../../../truefalse.dart';
import '../../../wordjumble.dart';
import '../../../flashcard.dart';
import '../../../synonymantonymitems.dart';
import '../../../verbhero.dart';
import '../../../jumbledwords.dart';
import '../../../matchword.dart';
import '../../../sentencefix.dart';
import '../../../whatnext.dart';
import '../../../punctuation.dart';
import '../../../tonguetwister.dart';

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final level = UserSession.cefrLevel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activities'),
        backgroundColor: Color(0xFF8ACBCC),
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('🗣️ Reading Fluency'),
          _activityCard(
            context,
            'Read with Me',
            'Read along with a voice model in karaoke style.',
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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TongueTwisterChallenge(),
                ),
              );
            },
          ),
          _sectionTitle('🧠 Comprehension'),
          _activityCard(
            context,
            'Story Snippets',
            'Listen to stories and answer “wh” questions.',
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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WhatHappensNextPage(),
                ),
              );
            },
          ),

          _sectionTitle('🔠 Spelling'),
          _activityCard(
            context,
            'Fill in the Blanks',
            'Complete words by adding missing letters.',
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
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const JumbledSpellingPage(),
                  ),
                ),
          ),

          _sectionTitle('🧩 Grammar + Sentence Order'),
          _activityCard(
            context,
            'Word Jumble (Expanded)',
            'Rearrange longer sentences under a time limit.',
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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VerbHeroPage()),
              );
            },
          ),

          _sectionTitle('📚 Vocabulary'),
          _activityCard(
            context,
            'Flashcard Explorer',
            'Learn new words with images and audio.',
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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SynAntMatchPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );

  Widget _activityCard(
    BuildContext context,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
