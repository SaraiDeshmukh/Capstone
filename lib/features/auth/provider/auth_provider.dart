import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:first_app/core/local/user_session.dart';
import 'package:flutter/material.dart';

class FirebaseAuthProvider with ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  Future<bool> login(String phone, String password) async {
    try {
      _loading = true;
      notifyListeners();
      var res = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: '$phone@readflow.com',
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

  Future<bool> signUp(String phone, String password, String name) async {
    try {
      _loading = true;
      notifyListeners();

      var res = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: '$phone@readflow.com',
        password: password,
      );
      if (res.user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(res.user!.uid)
            .set({
              "email": '$phone@readflow.com',
              "userName": name,
              "cefrLevel": 'A1',
              "role": "student",
            });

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

  String? _accessToken;
  String? get accessToken => _accessToken;

  /// Initiates a Google sign-in redirect. The browser navigates to Google's
  /// auth page; when it returns, [handleGoogleRedirectResult] picks up the
  /// result. Using redirect instead of a popup avoids browser popup-blockers.
  Future<void> signInWithGoogleRedirect() async {
    final GoogleAuthProvider googleProvider = GoogleAuthProvider();
    await FirebaseAuth.instance.signInWithRedirect(googleProvider);
    // Browser navigates away — nothing more to do here.
  }

  /// Must be called once on app startup (before checking currentUser) so that
  /// any pending redirect result is consumed and the new-user Firestore doc is
  /// created when needed.
  Future<UserCredential?> handleGoogleRedirectResult() async {
    try {
      final result = await FirebaseAuth.instance.getRedirectResult();
      if (result.user == null) return null;

      // Create a Firestore profile for brand-new Google users.
      if (result.additionalUserInfo?.isNewUser == true) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(result.user!.uid)
            .set({
              'email': result.user!.email,
              'userName': result.user!.displayName ?? 'Learner',
              'cefrLevel': 'A1',
              'role': 'student',
            });
      }

      _accessToken =
          (result.credential as OAuthCredential?)?.accessToken;
      notifyListeners();
      return result;
    } catch (e) {
      debugPrint('Error handling Google redirect result: $e');
      return null;
    }
  }
}
