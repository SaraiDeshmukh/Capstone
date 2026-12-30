import '../../core/local/learner_stats.dart';
import '../../core/local/user_session.dart';
import 'activity_info.dart';

/// True when a child has had one round of this game and should do "Find my
/// level" before playing it again. The questions can only fit a child whose
/// level is known.
///
/// Teachers trying out the games are never stopped, and the Word of the Day is
/// the same on every level.
bool asksForLevel(ActivityInfo info) =>
    !UserSession.isTeacher &&
    !UserSession.assessmentDone &&
    info != Activities.wordOfTheDay &&
    (LearnerStats.instance.games[info.savedName] ?? 0) > 0;
