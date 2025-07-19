import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:first_app/core/local/user_session.dart';
import 'package:flutter/material.dart';

class FirebaseAuthProvider with ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  Future<bool> login(String email, String password) async {
    try {
      _loading = true;
      notifyListeners();
      var res = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return res.user != null;
    } catch (e) {
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp(String email, String password, String name) async {
    try {
      _loading = true;
      notifyListeners();

      var res = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (res.user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(res.user!.uid)
            .set({"email": email, "userName": name, "cefrLevel": 'A1'});

        // await FirebaseFirestore.instance.collection('score').add({
        //   'uid' : FirebaseAuth.instance.currentUser!.uid,
        //   'score_toungue' : score,
        //   'total_score' : 100,
        //   'createdAt' :Timestamp.now(),
        // });
      }
      return res.user != null;
    } catch (e) {
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  logUserProgressToFirestore({required String activityName, required String category, required int pointsScored, required int totalPoints, required double wpm}) {}
}
 Future<void> logUserProgressToFirestore({
    required String activityName,
    required String category,
    required int pointsScored,
    required int totalPoints,
    double? wpm,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final progressData = {
      'activityName': activityName,
      'category': category,
      'pointsScored': pointsScored,
      'totalPoints': totalPoints,
      'timestamp': Timestamp.now(),
    };

    if (wpm != null) {
      progressData['wpm'] = wpm;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .add(progressData);
  }
