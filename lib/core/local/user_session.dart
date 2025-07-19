import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession with ChangeNotifier {
  static String cefrLevel = 'A1'; // Public static variable
  static String studentName = ''; // Public static variable
  static int _score = 0;
  static int _correctInARow = 0;

  String name = "";

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final auth = FirebaseAuth.instance.currentUser;

    final res =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(auth!.uid)
            .get();
    final user = res.data()!;
    await setUserName(user['userName']);
    await setCefrLevel(user['cefrLevel']);
    cefrLevel = prefs.getString('cefrLevel') ?? 'A1';
    studentName = prefs.getString('userName') ?? 'Learner';
    name = studentName;

    _score = prefs.getInt('score') ?? 0;
    _correctInARow = prefs.getInt('correctInARow') ?? 0;
    print(studentName);
    notifyListeners();
  }

  // Removed the getter: static String get cefrLevel => cefrLevel;

  static String get userName => studentName;
  static int get score => _score;
  static int get correctInARow => _correctInARow;

  static Future<void> setCefrLevel(String level) async {
    cefrLevel = level;
    final auth = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance.collection('users').doc(auth!.uid).update({
      'cefrLevel': cefrLevel,
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cefrLevel', level);
  }

  static Future<void> setUserName(String name) async {
    studentName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
  }

  static Future<void> setScore(int value) async {
    _score = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('score', value);
  }

  static Future<void> setCorrectInARow(int value) async {
    _correctInARow = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('correctInARow', value);
  }
}
