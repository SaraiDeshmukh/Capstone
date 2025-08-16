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

  Future<UserCredential?> signInWithGoogleAndGetCalendarToken() async {
    _loading = true;
    notifyListeners();

    try {
      // 1. Authenticate with Firebase using Google Sign-In (Popup for Web)
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      final FirebaseAuth auth = FirebaseAuth.instance;
      final UserCredential userCredential = await auth.signInWithPopup(
        googleProvider,
      );

      // Check if the user is signed in and has an access token
      if (userCredential.user != null) {
        // final idToken = await userCredential.user!.getIdToken();
        // print("User ID Token: $idToken");

        final OAuthCredential? credential =
            userCredential.credential as OAuthCredential?;
        if (credential != null && credential.accessToken != null) {
          if (userCredential.additionalUserInfo != null &&
              userCredential.additionalUserInfo!.isNewUser) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(userCredential.user!.uid)
                .set({
                  "email": userCredential.user!.email,
                  "userName": userCredential.user!.displayName,
                  "cefrLevel": 'A1',
                });
          }

          _accessToken = credential.accessToken;
          notifyListeners();
          print("Google API Access Token: ${credential.accessToken}");
          // You now have the access token that can be used to authenticate with Google APIs.
          return userCredential;
        } else {
          print("Failed to get Google API Access Token from credential.");
          return null;
        }
      } else {
        print("Google Sign-In failed or user cancelled.");
        return null;
      }
    } catch (e) {
      print("Error during Google Sign-In: $e");

      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
