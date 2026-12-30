import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/levels.dart';
import 'learner_stats.dart';
import 'progresslogger.dart';
import 'progressmanager.dart';

/// Who is signed in: their name, level, role and class.
///
/// One copy lives in the Provider at the top of the app. The static getters
/// read from it, so code without a BuildContext can use them too.
class UserSession with ChangeNotifier {
  static UserSession? _notifier;
  static void _notify() => _notifier?.notifyListeners();

  UserSession() {
    _notifier = this;
  }

  String _cefrLevel = 'A1';
  String _studentName = '';
  String? _uid;
  String _role = 'student'; // 'student' or 'teacher'
  String? _classCode; // a teacher's own code, or the class a child joined
  bool _assessmentDone = false;

  /// For widgets that watch this object.
  String get name => _studentName;

  static String get cefrLevel => _notifier?._cefrLevel ?? 'A1';
  static String get studentName => _notifier?._studentName ?? '';
  static String? get uid => _notifier?._uid;
  static String get role => _notifier?._role ?? 'student';
  static String? get classCode => _notifier?._classCode;
  static bool get isTeacher => role == 'teacher';

  /// True once the learner has done "Find my level".
  static bool get assessmentDone => _notifier?._assessmentDone ?? false;

  static String _key(String name) => uid == null ? name : '${name}_$uid';

  static DocumentReference<Map<String, dynamic>>? get _doc =>
      uid == null
          ? null
          : FirebaseFirestore.instance.collection('users').doc(uid);

  /// Saves to the account in the background. A slow or missing connection
  /// never holds up the screen.
  static void _saveOnline(Map<String, dynamic> values) {
    final doc = _doc;
    if (doc == null) return;
    unawaited(
      doc.update(values).catchError((Object e) {
        debugPrint('UserSession: could not save ${values.keys} online. $e');
      }),
    );
  }

  /// Loads the signed-in learner. Call after every sign-in.
  Future<void> init() async {
    _role = 'student'; // Never keep the last person's role.
    _classCode = null;
    _assessmentDone = false;
    final auth = FirebaseAuth.instance.currentUser;
    _uid = auth?.uid;

    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? user;
    if (auth != null) {
      try {
        final doc = _doc!;
        user = (await doc.get()).data();
        if (user == null) {
          // First sign-in with Google, or sign-up was cut short.
          user = {
            'email': auth.email,
            'userName': auth.displayName ?? 'Learner',
            'cefrLevel': 'A1',
            'role': 'student',
          };
          await doc.set(user, SetOptions(merge: true));
        }
        await prefs.setString(_key('cefrLevel'), user['cefrLevel'] ?? 'A1');
        await prefs.setString(_key('userName'), user['userName'] ?? 'Learner');
        _role = user['role'] ?? 'student';
        _classCode = user['classCode'];
        await _saveRoleHere(prefs);
        // Lets a teacher see when a child was last here.
        _saveOnline({'lastSeen': FieldValue.serverTimestamp()});
      } catch (e) {
        debugPrint('UserSession.init: offline, using what is saved here. $e');
        _role = prefs.getString(_key('role')) ?? 'student';
        _classCode = prefs.getString(_key('classCode'));
      }
    }

    // The names without a user id are from before accounts shared a device.
    _cefrLevel =
        prefs.getString(_key('cefrLevel')) ??
        prefs.getString('cefrLevel') ??
        'A1';
    if (!kLevels.contains(_cefrLevel)) _cefrLevel = 'A1';
    _studentName =
        prefs.getString(_key('userName')) ??
        prefs.getString('userName') ??
        'Learner';
    if (prefs.getBool('assessmentCompleted') == true && _uid != null) {
      // Saved before accounts shared a device: it belongs to whoever signs in
      // first, not to everyone after them.
      await prefs.setBool(_key('assessmentCompleted'), true);
      await prefs.remove('assessmentCompleted');
    }
    _assessmentDone =
        user?['assessmentCompleted'] == true ||
        (prefs.getBool(_key('assessmentCompleted')) ?? false);
    // Accounts from before 2027 never kept this online. A level above the
    // first one means that the learner did it, or has long outgrown it.
    if (!_assessmentDone &&
        user != null &&
        user['stats'] == null &&
        _cefrLevel != kLevels.first) {
      _assessmentDone = true;
      await prefs.setBool(_key('assessmentCompleted'), true);
      _saveOnline({'assessmentCompleted': true});
    }

    await UserProgressManager().loadResultsFromPrefs();
    final stats = user?['stats'];
    await LearnerStats.instance.load(
      cloud: stats is Map ? Map<String, dynamic>.from(stats) : null,
      online: user != null,
    );
    // First send what is still waiting here, then fetch the full list.
    unawaited(
      flushPendingLogs().whenComplete(UserProgressManager().syncWithAccount),
    );
    notifyListeners();
  }

  /// Keeps the role and class on the device, for when there is no internet.
  Future<void> _saveRoleHere(SharedPreferences prefs) async {
    await prefs.setString(_key('role'), _role);
    final code = _classCode;
    code == null
        ? await prefs.remove(_key('classCode'))
        : await prefs.setString(_key('classCode'), code);
  }

  /// Forgets everything about the person who signed out.
  void clear() {
    _cefrLevel = 'A1';
    _studentName = '';
    _uid = null;
    _role = 'student';
    _classCode = null;
    _assessmentDone = false;
    notifyListeners();
  }

  /// Moves the learner to [level]. The list of rounds for the old level is
  /// cleared; XP, badges and the online history stay.
  static Future<void> setCefrLevel(String level) async {
    final changed = level != cefrLevel;
    _notifier?._cefrLevel = level;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key('cefrLevel'), level);
    _saveOnline({'cefrLevel': level});
    if (changed) await UserProgressManager().resetResults();
    _notify();
  }

  /// The next level up, or the same one at the top.
  static String getNextCefrLevel() {
    final i = kLevels.indexOf(cefrLevel);
    return i >= 0 && i < kLevels.length - 1 ? kLevels[i + 1] : cefrLevel;
  }

  static Future<void> setAssessmentDone() async {
    _notifier?._assessmentDone = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key('assessmentCompleted'), true);
    _saveOnline({'assessmentCompleted': true});
    _notify();
  }

  static Future<void> setUserName(String name) async {
    _notifier?._studentName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key('userName'), name);
    _saveOnline({'userName': name});
    _notify();
  }

  /// Updates the role on screen. ClassCodeService saves it.
  static void setRoleLocal(String role) {
    _notifier?._role = role;
    _roleChanged();
  }

  /// Updates the class on screen. ClassCodeService saves it.
  static void setClassCodeLocal(String? code) {
    _notifier?._classCode = code;
    _roleChanged();
  }

  static void _roleChanged() {
    unawaited(
      SharedPreferences.getInstance().then(
        (prefs) => _notifier?._saveRoleHere(prefs),
      ),
    );
    _notify();
  }
}
