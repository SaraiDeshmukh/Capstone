import '../theme/levels.dart';
import 'learner_stats.dart';
import 'progressmanager.dart';
import 'user_session.dart';

/// A badge a learner can earn.
class BadgeInfo {
  const BadgeInfo(
    this.id,
    this.name,
    this.howTo,
    this.picture,
    this.goal,
    this.progress,
  );

  /// Saved with the learner's account. Never change it.
  final String id;
  final String name;

  /// What to do, in a child's words.
  final String howTo;

  /// A key in lib/data/pictures.dart.
  final String picture;
  final int goal;

  /// How far the learner is, counted towards [goal].
  final int Function(LearnerStats stats) progress;

  bool earnedBy(LearnerStats stats) => stats.badges.containsKey(id);
}

int _passed(LearnerStats s, SkillCategory c) => s.passed[c.savedName] ?? 0;

final List<BadgeInfo> kBadges = [
  BadgeInfo(
    'first_game',
    'First Steps',
    'Finish your first game',
    'badge_seedling',
    1,
    (s) => s.rounds,
  ),
  BadgeInfo(
    'games_10',
    'Busy Bee',
    'Finish 10 games',
    'bee',
    10,
    (s) => s.rounds,
  ),
  BadgeInfo(
    'games_50',
    'Star Player',
    'Finish 50 games',
    'badge_star',
    50,
    (s) => s.rounds,
  ),
  BadgeInfo(
    'explorer',
    'Explorer',
    'Try 5 different games',
    'compass',
    5,
    (s) => s.games.length,
  ),
  BadgeInfo(
    'all_games',
    'Puzzle Pro',
    'Try 14 different games',
    'badge_puzzle',
    14,
    (s) => s.games.length,
  ),
  BadgeInfo(
    'perfect_1',
    'Bullseye',
    'Get every answer right in a game',
    'badge_target',
    1,
    (s) => s.perfectRounds,
  ),
  BadgeInfo(
    'perfect_5',
    'Big Brain',
    'Get every answer right in 5 games',
    'badge_brain',
    5,
    (s) => s.perfectRounds,
  ),
  BadgeInfo(
    'streak_3',
    'On Fire',
    'Come back 3 days in a row',
    'badge_fire',
    3,
    (s) => s.bestStreak,
  ),
  BadgeInfo(
    'streak_7',
    'Week Winner',
    'Come back 7 days in a row',
    'badge_calendar',
    7,
    (s) => s.bestStreak,
  ),
  BadgeInfo(
    'streak_30',
    'Reading Royalty',
    'Come back 30 days in a row',
    'badge_crown',
    30,
    (s) => s.bestStreak,
  ),
  BadgeInfo(
    'words_5',
    'Word Collector',
    'Learn 5 Words of the Day',
    'badge_gem',
    5,
    (s) => s.dailyWords,
  ),
  BadgeInfo(
    'words_20',
    'Word Wizard',
    'Learn 20 Words of the Day',
    'vanish',
    20,
    (s) => s.dailyWords,
  ),
  BadgeInfo(
    'aloud_5',
    'Loud and Clear',
    'Pass 5 reading-aloud games',
    'badge_mic',
    5,
    (s) => _passed(s, SkillCategory.ReadingFluency),
  ),
  BadgeInfo(
    'spelling_5',
    'Super Speller',
    'Pass 5 spelling games',
    'badge_pencil',
    5,
    (s) => _passed(s, SkillCategory.Spelling),
  ),
  BadgeInfo(
    'grammar_5',
    'Sentence Builder',
    'Pass 5 sentence games',
    'act_fix',
    5,
    (s) => _passed(s, SkillCategory.Grammar),
  ),
  BadgeInfo(
    'stories_5',
    'Story Lover',
    'Pass 5 story games',
    'badge_book',
    5,
    (s) => _passed(s, SkillCategory.Comprehension),
  ),
  BadgeInfo(
    'minutes_60',
    'Reading Hour',
    'Play and read for 60 minutes',
    'badge_clock',
    60,
    (s) => s.seconds ~/ 60,
  ),
  BadgeInfo(
    'xp_500',
    'Treasure Chest',
    'Collect 500 XP',
    'badge_trophy',
    500,
    (s) => s.xp,
  ),
  BadgeInfo(
    'level_2',
    'Lift Off',
    'Reach Level 2',
    'badge_rocket',
    2,
    (s) => levelNumber(UserSession.cefrLevel),
  ),
  BadgeInfo(
    'level_4',
    'High Flyer',
    'Reach Level 4',
    'badge_rainbow',
    4,
    (s) => levelNumber(UserSession.cefrLevel),
  ),
];
