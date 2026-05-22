import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'progressmanager.dart';

class UserSession with ChangeNotifier {
  // Static singleton reference so static setters can trigger Provider rebuilds.
  static UserSession? _notifier;
  static void _notify() => _notifier?.notifyListeners();

  UserSession() {
    _notifier = this;
  }

  static String cefrLevel = 'A1';
  static String studentName = '';
  static int score = 0;
  static int correctInARow = 0;
  static String? uid;
  String name = "";

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final auth = FirebaseAuth.instance.currentUser;
    
    if (auth != null) {
      uid = auth.uid;
      try {
        final res = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        final user = res.data();
        if (user != null) {
          await setUserName(user['userName'] ?? 'Learner');
          await setCefrLevel(user['cefrLevel'] ?? 'A1');
        }
      } catch (e) {
        debugPrint('UserSession.init: Firestore read failed, using cached prefs. $e');
      }
    }
    
    cefrLevel = prefs.getString('cefrLevel') ?? 'A1';
    studentName = prefs.getString('userName') ?? 'Learner';
    name = studentName;
    score = prefs.getInt('score') ?? 0;
    correctInARow = prefs.getInt('correctInARow') ?? 0;

    // Restore activity results so canLevelUpCEFR() works correctly after
    // an app restart (without this the singleton's _results list is empty).
    await UserProgressManager().loadResultsFromPrefs();

    notifyListeners();
  }

  static String get userName => studentName;
  static int get userScore => score;
  static int get userCorrectInARow => correctInARow;

  static Future<void> setUid(String newUid) async {
    uid = newUid;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', newUid);
  }

  static Future<void> loadUid() async {
    final prefs = await SharedPreferences.getInstance();
    uid = prefs.getString('uid');
  }

  static Future<void> setCefrLevel(String level) async {
    String previousLevel = cefrLevel;
    cefrLevel = level;
    
    // Persist locally first so the UI never blocks on a network round-trip.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cefrLevel', level);

    // Firestore sync fires in the background — failure is logged but never
    // propagated, so a slow/offline connection won't freeze the level switch.
    final auth = FirebaseAuth.instance.currentUser;
    if (auth != null) {
      FirebaseFirestore.instance.collection('users').doc(auth.uid).update({
        'cefrLevel': cefrLevel,
      }).catchError((e) {
        debugPrint('UserSession.setCefrLevel: background Firestore sync failed. $e');
      });
    }
    
    // Reset local activity progress if CEFR level changed (but keep Firestore data)
    if (previousLevel != level) {
      await resetLocalActivityProgress();
    }
    _notify();
  }

  static Future<void> resetLocalActivityProgress() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Reset only local SharedPreferences for activities
    final keys = prefs.getKeys();
    final activityKeys = keys.where((key) => 
      key.startsWith('activity_') || 
      key.startsWith('lesson_') || 
      key.startsWith('progress_') ||
      key.startsWith('completed_') ||
      key.startsWith('unlocked_') ||
      key.contains('_progress') ||
      key.contains('_completed') ||
      key.contains('_score') ||
      key.contains('_level')
    ).toList();
    
    // Remove all activity-related keys from SharedPreferences only
    for (String key in activityKeys) {
      await prefs.remove(key);
    }

    // Clear UserProgressManager results so the level-up check starts fresh
    // for the new CEFR level (the 'activityResults' key doesn't match the
    // patterns above, so it must be reset explicitly).
    await UserProgressManager().resetResults();

    // Reset global progress locally
    await setScore(0);
    await setCorrectInARow(0);
    
    // Update Firestore with new reset values but don't delete existing activity data
    final auth = FirebaseAuth.instance.currentUser;
    if (auth != null && uid != null) {
      try {
        final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
        
        // Only update current progress values, don't delete historical data
        await userDoc.update({
          'score': 0,
          'correctInARow': 0,
          'lastResetTimestamp': FieldValue.serverTimestamp(),
          'resetReason': 'CEFR level change to $cefrLevel',
          'cefrLevel': cefrLevel, // Ensure the correct level is saved
        });
        
      } catch (e) {
        debugPrint('Error updating reset info in Firestore: $e');
      }
    }
  }
  
  static String getNextCefrLevel() {
  const levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  final currentIndex = levels.indexOf(cefrLevel);
  if (currentIndex >= 0 && currentIndex < levels.length - 1) {
    return levels[currentIndex + 1];
  }
  return cefrLevel; // Already at top
} //NEW


  static Future<void> setUserName(String name) async {
    studentName = name;
    _notifier?.name = name; // keep instance field in sync for context.watch()
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    _notify();
  }

  static Future<void> setScore(int value) async {
    score = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('score', value);
    _notify();
  }

  static Future<void> setCorrectInARow(int value) async {
    correctInARow = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('correctInARow', value);
    _notify();
  }
}