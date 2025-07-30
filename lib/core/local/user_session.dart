import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession with ChangeNotifier {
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
      final res = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      
      final user = res.data();
      if (user != null) {
        await setUserName(user['userName'] ?? 'Learner');
        await setCefrLevel(user['cefrLevel'] ?? 'A1');
      }
    }
    
    cefrLevel = prefs.getString('cefrLevel') ?? 'A1';
    studentName = prefs.getString('userName') ?? 'Learner';
    name = studentName;
    score = prefs.getInt('score') ?? 0;
    correctInARow = prefs.getInt('correctInARow') ?? 0;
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
    
    final auth = FirebaseAuth.instance.currentUser;
    if (auth != null) {
      await FirebaseFirestore.instance.collection('users').doc(auth.uid).update({
        'cefrLevel': cefrLevel,
      });
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cefrLevel', level);
    
    // Reset local activity progress if CEFR level changed (but keep Firestore data)
    if (previousLevel != level) {
      await resetLocalActivityProgress();
    }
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
        
        print('Reset local progress for CEFR level change to $cefrLevel');
        
      } catch (e) {
        print('Error updating reset info in Firestore: $e');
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
  }

  static Future<void> setScore(int value) async {
    score = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('score', value);
  }

  static Future<void> setCorrectInARow(int value) async {
    correctInARow = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('correctInARow', value);
  }
}