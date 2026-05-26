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

// ─── Section accent colours ────────────────────────────────────────────────────
const Color _fluencyColor       = Color(0xFFE05252); // red accent (icon tint)
const Color _comprehensionColor = Color(0xFF00A889); // teal
const Color _spellingColor      = Color(0xFF8B72FF); // purple
const Color _grammarColor       = Color(0xFFE8960A); // amber
const Color _vocabularyColor    = Color(0xFF3DAA5A); // forest green

// Section pill background colours (warm cream palette)
const Color _fluencyPill       = Color(0xFFF2C33C); // sun yellow
const Color _comprehensionPill = Color(0xFF5AB77A); // leaf green
const Color _spellingPill      = Color(0xFF78B0CF); // sky blue
const Color _grammarPill       = Color(0xFFD24B3C); // berry
const Color _vocabularyPill    = Color(0xFFC45A33); // terracotta

class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({super.key});
  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage>
    with SingleTickerProviderStateMixin {
  Map<String, int> _counts = {};
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 450))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _loadCounts();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/signin');
      }
    });
  }

  @override
  void dispose() { _fadeCtrl.dispose(); super.dispose(); }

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
        'Read With Me':              pm.getCompletionCount('Read With Me'),
        'Punctuation & Expression':  pm.getCompletionCount('Punctuation & Expression'),
        'Tongue Twister Challenge':  pm.getCompletionCount('Tongue Twister Challenge'),
        'Story Snippets':            pm.getCompletionCount('Story Snippets'),
        'True or False':             pm.getCompletionCount('True or False'),
        'What Happens Next?':        pm.getCompletionCount('What Happens Next?'),
        'Fill in the Blanks':        pm.getCompletionCount('Fill in the Blanks'),
        'Match the Word':            pm.getCompletionCount('Match the Word'),
        'Jumbled Spelling':          pm.getCompletionCount('Jumbled Spelling'),
        'Word Jumble':               pm.getCompletionCount('Word Jumble'),
        'Fix the Sentence':          pm.getCompletionCount('Fix the Sentence'),
        'Verb Hero':                 pm.getCompletionCount('Verb Hero'),
        'Flashcard Explorer':        pm.getCompletionCount('Flashcard Explorer'),
        'Word of the Day':           pm.getCompletionCount('Word of the Day'),
        'Synonym & Antonym Match':   pm.getCompletionCount('Synonym & Antonym Match'),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = UserSession.cefrLevel;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: DotGridBackground(
        child: FadeTransition(
        opacity: _fadeAnim,
        child: Column(children: [

          // ── Header — warm cream with Back, title, and ✨ Pick a quest chip ─
          RfPageHeader(
            title: 'Activities',
            backgroundColor: AppColors.pageBg,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: AppColors.ink, width: 2),
                boxShadow: AppShadows.pop,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('✨', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text('Pick a quest',
                    style: AppText.body(11,
                        color: AppColors.ink, w: FontWeight.w700)),
              ]),
            ),
            bottom: Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.xl2),
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: AppShadows.popLg,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(level,
                      style: AppText.head(32,
                          color: Colors.white, w: FontWeight.w800)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Your Level',
                          style: AppText.body(9,
                              color: Colors.white70, w: FontWeight.w600)),
                      Text('CEFR',
                          style: AppText.head(12,
                              color: Colors.white, w: FontWeight.w700)),
                    ],
                  ),
                ]),
              ),
            ]),
          ),

          // ── Activity list ──────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              physics: const BouncingScrollPhysics(),
              children: [

                // ── Comprehension — 25 XP ─────────────────────────────────
                RfSectionTitle('Comprehension',
                    color: _comprehensionPill, emoji: '🧠'),
                RfActivityCard(
                  title: 'Story Snippets',
                  subtitle: 'Listen to stories and answer questions.',
                  icon: Icons.menu_book_rounded,
                  color: _comprehensionColor,
                  minuteLabel: '6 min',
                  xpLabel: '+25 XP',
                  completionCount: _counts['Story Snippets'] ?? 0,
                  onTap: () => _navigateTo(const StorySnippetsPage()),
                ),
                RfActivityCard(
                  title: 'True or False',
                  subtitle: 'Read a passage and decide if each statement is true or false.',
                  icon: Icons.fact_check_rounded,
                  color: _comprehensionColor,
                  minuteLabel: '5 min',
                  xpLabel: '+25 XP',
                  completionCount: _counts['True or False'] ?? 0,
                  onTap: () => _navigateTo(const TrueFalsePage()),
                ),
                RfActivityCard(
                  title: 'What Happens Next?',
                  subtitle: 'Predict story outcomes from clues.',
                  icon: Icons.psychology_rounded,
                  color: _comprehensionColor,
                  minuteLabel: '4 min',
                  xpLabel: '+25 XP',
                  completionCount: _counts['What Happens Next?'] ?? 0,
                  onTap: () => _navigateTo(const WhatHappensNextPage()),
                ),

                // ── Vocabulary — 25 XP ────────────────────────────────────
                RfSectionTitle('Vocabulary',
                    color: _vocabularyPill, emoji: '📚'),
                RfActivityCard(
                  title: 'Flashcard Explorer',
                  subtitle: 'Learn new words with images and audio.',
                  icon: Icons.view_carousel_rounded,
                  color: _vocabularyColor,
                  minuteLabel: '5 min',
                  xpLabel: '+25 XP',
                  completionCount: _counts['Flashcard Explorer'] ?? 0,
                  onTap: () => _navigateTo(const FlashcardExplorer()),
                ),
                RfActivityCard(
                  title: 'Word of the Day',
                  subtitle: 'One daily word with examples, audio, and a quiz.',
                  icon: Icons.today_rounded,
                  color: _vocabularyColor,
                  minuteLabel: '3 min',
                  xpLabel: '+25 XP',
                  completionCount: _counts['Word of the Day'] ?? 0,
                  onTap: () => _navigateTo(const WordOfTheDayPage()),
                ),
                RfActivityCard(
                  title: 'Synonym / Antonym Match',
                  subtitle: 'Match words to their meanings or opposites.',
                  icon: Icons.compare_arrows_rounded,
                  color: _vocabularyColor,
                  minuteLabel: '5 min',
                  xpLabel: '+25 XP',
                  completionCount: _counts['Synonym & Antonym Match'] ?? 0,
                  onTap: () => _navigateTo(const SynAntMatchPage()),
                ),

                // ── Reading Fluency — 20 XP ───────────────────────────────
                RfSectionTitle('Reading Fluency',
                    color: _fluencyPill, emoji: '🎤'),
                RfActivityCard(
                  title: 'Read with Me',
                  subtitle: 'Read along karaoke-style with a voice model.',
                  icon: Icons.mic_none_rounded,
                  color: _fluencyColor,
                  minuteLabel: '5 min',
                  xpLabel: '+20 XP',
                  completionCount: _counts['Read With Me'] ?? 0,
                  onTap: () => _navigateTo(const ReadWithMePage()),
                ),
                RfActivityCard(
                  title: 'Punctuation & Expression',
                  subtitle: 'Place punctuation marks and hear sentences with tone.',
                  icon: Icons.format_quote_rounded,
                  color: _fluencyColor,
                  minuteLabel: '7 min',
                  xpLabel: '+20 XP',
                  completionCount: _counts['Punctuation & Expression'] ?? 0,
                  onTap: () => _navigateTo(const PunctuationExpressionPage()),
                ),
                RfActivityCard(
                  title: 'Tongue Twister Challenge',
                  subtitle: 'Practise articulation and speed with fun twisters.',
                  icon: Icons.record_voice_over_rounded,
                  color: _fluencyColor,
                  minuteLabel: '3 min',
                  xpLabel: '+20 XP',
                  isHot: true,
                  completionCount: _counts['Tongue Twister Challenge'] ?? 0,
                  onTap: () => _navigateTo(const TongueTwisterChallenge()),
                ),

                // ── Spelling — 15 XP ──────────────────────────────────────
                RfSectionTitle('Spelling',
                    color: _spellingPill, emoji: '✏️'),
                RfActivityCard(
                  title: 'Fill in the Blanks',
                  subtitle: 'Complete words by adding missing letters.',
                  icon: Icons.edit_rounded,
                  color: _spellingColor,
                  minuteLabel: '5 min',
                  xpLabel: '+15 XP',
                  completionCount: _counts['Fill in the Blanks'] ?? 0,
                  onTap: () => _navigateTo(SpellingGamePage(initialLevel: level)),
                ),
                RfActivityCard(
                  title: 'Match the Word',
                  subtitle: 'Listen to the word and choose the correct spelling.',
                  icon: Icons.hearing_rounded,
                  color: _spellingColor,
                  minuteLabel: '5 min',
                  xpLabel: '+15 XP',
                  completionCount: _counts['Match the Word'] ?? 0,
                  onTap: () => _navigateTo(const MatchTheWordPage()),
                ),
                RfActivityCard(
                  title: 'Jumbled Spelling',
                  subtitle: 'Drag letters into the correct order.',
                  icon: Icons.shuffle_rounded,
                  color: _spellingColor,
                  minuteLabel: '4 min',
                  xpLabel: '+15 XP',
                  completionCount: _counts['Jumbled Spelling'] ?? 0,
                  onTap: () => _navigateTo(const JumbledSpellingPage()),
                ),

                // ── Grammar & Sentence Order — 15 XP ─────────────────────
                RfSectionTitle('Grammar & Sentence Order',
                    color: _grammarPill, emoji: '📝'),
                RfActivityCard(
                  title: 'Word Jumble',
                  subtitle: 'Rearrange longer sentences under a time limit.',
                  icon: Icons.timer_rounded,
                  color: _grammarColor,
                  minuteLabel: '6 min',
                  xpLabel: '+15 XP',
                  completionCount: _counts['Word Jumble'] ?? 0,
                  onTap: () => _navigateTo(const WordJumbleExpandedPage()),
                ),
                RfActivityCard(
                  title: 'Fix the Sentence',
                  subtitle: 'Spot and correct grammar or spelling mistakes.',
                  icon: Icons.build_rounded,
                  color: _grammarColor,
                  minuteLabel: '5 min',
                  xpLabel: '+15 XP',
                  completionCount: _counts['Fix the Sentence'] ?? 0,
                  onTap: () => _navigateTo(const FixTheSentencePage()),
                ),
                RfActivityCard(
                  title: 'Verb Hero',
                  subtitle: 'Pick the correct verb form under different tenses.',
                  icon: Icons.fitness_center_rounded,
                  color: _grammarColor,
                  minuteLabel: '5 min',
                  xpLabel: '+15 XP',
                  completionCount: _counts['Verb Hero'] ?? 0,
                  onTap: () => _navigateTo(const VerbHeroPage()),
                ),
              ],
            ),
          ),
        ]),
      ),
      ),
    );
  }
}
