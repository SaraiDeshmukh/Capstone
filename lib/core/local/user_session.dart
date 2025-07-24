import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession with ChangeNotifier {
  static String cefrLevel = 'A1';
  static String studentName = '';
  static int _score = 0;
  static int _correctInARow = 0;
  static String? uid; //added

  String name = "";

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final auth = FirebaseAuth.instance.currentUser;

    if (auth != null) {
      uid = auth.uid;//changed

      final res = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final user = res.data();
      if (user != null) {
        await setUserName(user['userName'] ?? 'Learner');
        await setCefrLevel(user['cefrLevel'] ?? 'A1'); // added
      }
    }

    cefrLevel = prefs.getString('cefrLevel') ?? 'A1';
    studentName = prefs.getString('userName') ?? 'Learner';
    name = studentName;

    _score = prefs.getInt('score') ?? 0;
    _correctInARow = prefs.getInt('correctInARow') ?? 0;

    notifyListeners();
  }

  static String get userName => studentName;
  static int get score => _score;
  static int get correctInARow => _correctInARow;

  static Future<void> setUid(String newUid) async {
    uid = newUid;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', newUid);
  }// added this method

  static Future<void> loadUid() async {
    final prefs = await SharedPreferences.getInstance();
    uid = prefs.getString('uid');
  }//added this method

  static Future<void> setCefrLevel(String level) async {
    cefrLevel = level;
    final auth = FirebaseAuth.instance.currentUser;

    if (auth != null) {
      await FirebaseFirestore.instance.collection('users').doc(auth.uid).update({
        'cefrLevel': cefrLevel,
      });
    }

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
