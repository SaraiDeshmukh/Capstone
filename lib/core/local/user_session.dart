import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'progressmanager.dart';
import 'progresslogger.dart';

class UserSession with ChangeNotifier {
  // ── Singleton reference so static helpers can trigger Provider rebuilds ──
  static UserSession? _notifier;
  static void _notify() => _notifier?.notifyListeners();

  UserSession() {
    _notifier = this;
  }

  // ── Instance storage (was static — now lives on the singleton instance) ──
  String  _cefrLevel    = 'A1';
  String  _studentName  = '';
  int     _score        = 0;
  int     _correctInARow = 0;
  String? _uid;
  String  _role         = 'student';   // 'student' | 'teacher'
  String? _classCode;                  // teacher's own code, or the code a student joined

  /// Kept for backward-compat: widgets that call `session.name` in a watch().
  String name = '';

  // ── Static getters — delegate to the singleton so call-sites don't change ──
  static String  get cefrLevel     => _notifier?._cefrLevel     ?? 'A1';
  static String  get studentName   => _notifier?._studentName   ?? '';
  static int     get score         => _notifier?._score         ?? 0;
  static int     get correctInARow => _notifier?._correctInARow ?? 0;
  static String? get uid           => _notifier?._uid;
  static String  get role          => _notifier?._role          ?? 'student';
  static String? get classCode     => _notifier?._classCode;
  static bool    get isTeacher     => role == 'teacher';

  // Legacy getters kept for compatibility.
  static String get userName       => studentName;
  static int    get userScore      => score;
  static int    get userCorrectInARow => correctInARow;

  // ── init ──────────────────────────────────────────────────────────────────
  Future<void> init() async {
    // Reset role to the safe default before reading Firestore.
    // This prevents a stale 'teacher' role from a previous session being used
    // if init() is somehow awaited before the Firestore read completes.
    _role      = 'student';
    _classCode = null;

    final prefs = await SharedPreferences.getInstance();
    final auth  = FirebaseAuth.instance.currentUser;

    if (auth != null) {
      _uid = auth.uid;
      try {
        final res = await FirebaseFirestore.instance
            .collection('users')
            .doc(_uid)
            .get();
        final user = res.data();
        if (user != null) {
          await setUserName(user['userName'] ?? 'Learner');
          // Loading the saved level is not a level change. Going through
          // setCefrLevel here wiped XP on every refresh for anyone above A1,
          // because a new session always starts out as A1.
          _cefrLevel = (user['cefrLevel'] as String?) ?? 'A1';
          await prefs.setString('cefrLevel', _cefrLevel);
          _role      = (user['role']      as String?) ?? 'student';
          _classCode = user['classCode']  as String?;
        }
        // Stamp lastSeen so the educator dashboard can show when a student
        // was last active without querying the progress subcollection.
        FirebaseFirestore.instance
            .collection('users')
            .doc(_uid)
            .update({'lastSeen': FieldValue.serverTimestamp()})
            .catchError((e) => debugPrint('UserSession.init: lastSeen update failed. $e'));
      } catch (e) {
        debugPrint('UserSession.init: Firestore read failed, using cached prefs. $e');
      }
    }

    _cefrLevel    = prefs.getString('cefrLevel')     ?? 'A1';
    _studentName  = prefs.getString('userName')      ?? 'Learner';
    name          = _studentName;
    _score        = prefs.getInt('score')            ?? 0;
    _correctInARow = prefs.getInt('correctInARow')   ?? 0;

    // Restore activity results so canLevelUpCEFR() works correctly after
    // an app restart (without this the singleton's _results list is empty).
    await UserProgressManager().loadResultsFromPrefs();

    // Flush any progress records that failed to write in previous sessions.
    await flushPendingLogs();

    notifyListeners();
  }

  // ── Static setters ────────────────────────────────────────────────────────

  static Future<void> setUid(String newUid) async {
    _notifier?._uid = newUid;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', newUid);
  }

  static Future<void> loadUid() async {
    final prefs = await SharedPreferences.getInstance();
    _notifier?._uid = prefs.getString('uid');
  }

  static Future<void> setCefrLevel(String level) async {
    final previous = cefrLevel;
    _notifier?._cefrLevel = level;

    // Persist locally first so the UI never blocks on a network round-trip.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cefrLevel', level);

    // Firestore sync fires in the background — failure is logged but never
    // propagated, so a slow/offline connection won't freeze the level switch.
    final auth = FirebaseAuth.instance.currentUser;
    if (auth != null) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(auth.uid)
          .update({'cefrLevel': level}).catchError((e) {
        debugPrint('UserSession.setCefrLevel: background Firestore sync failed. $e');
      });
    }

    // Reset local activity progress if CEFR level changed (keep Firestore data).
    if (previous != level) {
      await resetLocalActivityProgress();
    }
    _notify();
  }

  /// Keys that are known to belong to activity state.
  /// Using an explicit prefix-list avoids accidentally deleting unrelated keys
  /// like 'ttsRate' or 'cefrLevel' that a broad contains() check might hit.
  static const Set<String> _activityPrefixes = {
    'activity_',
    'lesson_',
    'progress_',
    'completed_',
    'unlocked_',
  };

  static Future<void> resetLocalActivityProgress() async {
    final prefs = await SharedPreferences.getInstance();

    // Only remove keys that start with one of the known activity prefixes.
    // Broad contains() patterns (e.g. '_score', '_level') are intentionally
    // avoided — they can silently delete unrelated prefs like 'cefrLevel'.
    final activityKeys = prefs
        .getKeys()
        .where((key) =>
            _activityPrefixes.any((prefix) => key.startsWith(prefix)))
        .toList();

    for (final key in activityKeys) {
      await prefs.remove(key);
    }

    // Clear UserProgressManager results (their key doesn't match any prefix
    // above — must be reset explicitly).
    await UserProgressManager().resetResults();

    // Reset score counters.
    await setScore(0);
    await setCorrectInARow(0);

    // Update Firestore — only current-progress fields, no historical deletion.
    final auth = FirebaseAuth.instance.currentUser;
    if (auth != null && uid != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .update({
          'score': 0,
          'correctInARow': 0,
          'lastResetTimestamp': FieldValue.serverTimestamp(),
          'resetReason': 'CEFR level change to $cefrLevel',
          'cefrLevel': cefrLevel,
        });
      } catch (e) {
        debugPrint('UserSession.resetLocalActivityProgress: Firestore update failed. $e');
      }
    }
  }

  static String getNextCefrLevel() {
    const levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    final idx = levels.indexOf(cefrLevel);
    if (idx >= 0 && idx < levels.length - 1) return levels[idx + 1];
    return cefrLevel; // Already at top.
  }

  static Future<void> setUserName(String name) async {
    _notifier?._studentName = name;
    _notifier?.name = name; // keep instance field in sync for context.watch()
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    _notify();
  }

  static Future<void> setScore(int value) async {
    _notifier?._score = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('score', value);
    _notify();
  }

  static Future<void> setCorrectInARow(int value) async {
    _notifier?._correctInARow = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('correctInARow', value);
    _notify();
  }

  /// Updates the in-memory role and triggers a Provider rebuild.
  /// The Firestore write is handled by [ClassCodeService] before this is called.
  static void setRoleLocal(String role) {
    _notifier?._role = role;
    _notify();
  }

  /// Updates the in-memory classCode and triggers a Provider rebuild.
  static void setClassCodeLocal(String? code) {
    _notifier?._classCode = code;
    _notify();
  }
}
