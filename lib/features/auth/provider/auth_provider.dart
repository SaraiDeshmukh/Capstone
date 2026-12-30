import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/class_code_service.dart';

/// How "Continue with Google" ended.
class GoogleResult {
  const GoogleResult({this.problem, this.signedIn = false, this.isNew = false});

  /// What went wrong, in words for the person signing in. Null when nothing
  /// did, or when they closed the Google window themselves.
  final String? problem;
  final bool signedIn;

  /// True the first time someone uses ReadFlow with this Google account.
  final bool isNew;
}

/// Signing up, signing in, and getting back in.
///
/// Every method returns null when it worked, or a sentence that says what to
/// do about the problem.
class FirebaseAuthProvider with ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  static DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  /// A phone account with no email is stored under a made-up address, because
  /// Firebase passwords need one. No email can be sent to it.
  ///
  /// With a grown-up's email, the account uses that email, so a forgotten
  /// password can be reset. The phone number then works on the devices that
  /// have seen both (see [_emailsFor]); elsewhere they sign in with the email.
  static const _phoneDomain = '@phone.readflow.sarai.quest';

  /// Accounts made before December 2026 are under this one. Signing in still
  /// tries it, so they carry on as before.
  static const _oldPhoneDomain = '@readflow.com';
  static bool isPhoneAccount(String? email) =>
      email != null &&
      (email.endsWith(_phoneDomain) || email.endsWith(_oldPhoneDomain));

  /// The Firebase address for what someone typed: their email, or the made-up
  /// one for their phone number. Null if it is neither.
  static String? accountFor(String typed) {
    final text = typed.trim().toLowerCase();
    if (text.contains('@')) {
      return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text) ? text : null;
    }
    if (RegExp(r'[a-z]').hasMatch(text)) return null;
    var digits = text.replaceAll(RegExp(r'\D'), '');
    // +91 98765 43210 and 098765 43210 are the same number.
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits.length == 10 ? '$digits$_phoneDomain' : null;
  }

  static const badAccount =
      'Type a 10-digit phone number, or an email address like name@example.com.';

  static const badEmail = 'Type an email address, like name@example.com.';

  /// A typed email address, tidied up. Null if it is not one.
  static String? emailFrom(String typed) =>
      typed.contains('@') ? accountFor(typed) : null;

  /// The ten digits inside a phone account's made-up address.
  static String phoneOf(String account) => account.split('@').first;

  // ── Which email goes with a phone number, on this device ──────────────────

  static String _key(String phone) => 'emailsFor_$phone';

  static Future<List<String>> _emailsFor(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key(phone)) ?? const [];
  }

  /// Newest first. Brothers and sisters can share a phone number.
  static Future<void> _remember(String phone, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(phone), [
      email,
      ...(prefs.getStringList(_key(phone)) ?? const <String>[])
          .where((e) => e != email)
          .take(2),
    ]);
  }

  /// Keeps the number in the account too, so another device can learn it.
  /// Nothing depends on it, so a failure is not the person's problem.
  static Future<void> _savePhone(String uid, String phone) async {
    try {
      await _profile(uid).set({'phone': phone}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('savePhone: $e');
    }
  }

  Future<T> _busy<T>(Future<T> Function() work) async {
    _loading = true;
    notifyListeners();
    try {
      return await work();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  static String _explain(Object error) {
    final code = error is FirebaseException ? error.code : '';
    return switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-login-credentials' ||
      'INVALID_LOGIN_CREDENTIALS' =>
        "That doesn't match an account. Check the phone number or email, "
            'then type the password again.',
      'too-many-requests' =>
        'Too many tries. Wait a few minutes, then try again.',
      'network-request-failed' || 'unavailable' =>
        "You're not connected to the internet. Check your connection and "
            'try again.',
      'email-already-in-use' =>
        'There is already an account with this phone number or email. '
            'Sign in instead.',
      'weak-password' => 'Choose a longer password: at least 6 characters.',
      'invalid-email' => badAccount,
      'user-disabled' => 'This account has been switched off.',
      'operation-not-allowed' =>
        'This way of signing in is switched off at the moment.',
      'unauthorized-domain' =>
        'Google sign-in is not set up for this web address yet. Use a phone '
            'number or email instead.',
      'account-exists-with-different-credential' =>
        'There is already an account with this email. Sign in with its '
            'password instead.',
      'credential-already-in-use' || 'provider-already-linked' =>
        'That Google account already belongs to another ReadFlow account.',
      'requires-recent-login' =>
        'To keep the account safe, sign out, sign in again, and then try once '
            'more.',
      _ => 'Something went wrong. Please try again in a moment.',
    };
  }

  Future<String?> login(String typed, String password) => _busy(() async {
    final account = accountFor(typed);
    if (account == null) return badAccount;
    final byPhone = isPhoneAccount(account);
    try {
      // A phone number may stand for an account that uses an email.
      final tries = [
        if (byPhone) ...[
          ...await _emailsFor(phoneOf(account)),
          '${phoneOf(account)}$_oldPhoneDomain',
        ],
        account,
      ];
      for (final (i, address) in tries.indexed) {
        try {
          final result = await _auth.signInWithEmailAndPassword(
            email: address,
            password: password.trim(),
          );
          if (!byPhone) await _learnPhone(result.user!.uid, address);
          return null;
        } on FirebaseException catch (e) {
          if (i == tries.length - 1 || !_wrongDetails(e.code)) rethrow;
        }
      }
      return null;
    } catch (e) {
      debugPrint('login: $e');
      if (byPhone && e is FirebaseException && _wrongDetails(e.code)) {
        return "That doesn't match. Check the number and password. Did a "
            "grown-up add their email? Then type the email instead.";
      }
      return _explain(e);
    }
  });

  static bool _wrongDetails(String code) => const {
    'invalid-credential',
    'wrong-password',
    'user-not-found',
    'invalid-login-credentials',
    'INVALID_LOGIN_CREDENTIALS',
  }.contains(code);

  Future<void> _learnPhone(String uid, String email) async {
    try {
      final phone = (await _profile(uid).get()).data()?['phone'];
      if (phone is String) await _remember(phone, email);
    } catch (e) {
      debugPrint('learnPhone: $e');
    }
  }

  /// [grownUpEmail] is optional, and only counts with a phone number.
  Future<String?> signUp({
    required String typed,
    required String password,
    required String name,
    required bool teacher,
    String grownUpEmail = '',
  }) => _busy(() async {
    var account = accountFor(typed);
    if (account == null) return badAccount;
    String? phone;
    if (isPhoneAccount(account)) {
      phone = phoneOf(account);
      if (grownUpEmail.trim().isNotEmpty) {
        final email = emailFrom(grownUpEmail);
        if (email == null) return badEmail;
        account = email;
      }
    }
    final withBoth = phone != null && !isPhoneAccount(account);
    try {
      // An older account with this number and password is theirs already.
      if (phone != null && !withBoth && await _hasOld(phone, password)) {
        return 'There is already an account with this phone number. Sign in '
            'instead.';
      }
      final result = await _auth.createUserWithEmailAndPassword(
        email: account,
        password: password.trim(),
      );
      final user = result.user!;
      // If the next steps are cut short, the name is still known.
      await user.updateDisplayName(name);
      if (withBoth) await _remember(phone, account);
      await _profile(user.uid).set({
        'email': account,
        'userName': name,
        'cefrLevel': 'A1',
        'role': 'student',
      });
      if (withBoth) await _savePhone(user.uid, phone);
      if (teacher) await ClassCodeService.registerAsTeacher(user.uid);
      return null;
    } catch (e) {
      debugPrint('signUp: $e');
      if (withBoth &&
          e is FirebaseException &&
          e.code == 'email-already-in-use') {
        return 'That email already has a ReadFlow account. Use another email, '
            'or sign in with that one.';
      }
      return _explain(e);
    }
  });

  Future<bool> _hasOld(String phone, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: '$phone$_oldPhoneDomain',
        password: password.trim(),
      );
      await _auth.signOut();
      return true;
    } on FirebaseException catch (e) {
      if (_wrongDetails(e.code)) return false;
      rethrow;
    }
  }

  // ── Google ─────────────────────────────────────────────────────────────────

  static const _pendingTeacher = 'googleSignUpAsTeacher';

  /// Signs in with Google in a small window. If the browser blocks windows,
  /// the whole page goes to Google and comes back.
  Future<GoogleResult> continueWithGoogle({bool teacher = false}) =>
      _busy(() async {
        try {
          final result = await _auth.signInWithPopup(GoogleAuthProvider());
          return _afterGoogle(result, teacher: teacher);
        } on FirebaseException catch (e) {
          switch (e.code) {
            case 'popup-closed-by-user':
            case 'cancelled-popup-request':
            case 'user-cancelled':
              return const GoogleResult();
            case 'popup-blocked':
            case 'operation-not-supported-in-this-environment':
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(_pendingTeacher, teacher);
              await _auth.signInWithRedirect(GoogleAuthProvider());
              return const GoogleResult();
          }
          debugPrint('continueWithGoogle: $e');
          return GoogleResult(problem: _explain(e));
        } catch (e) {
          debugPrint('continueWithGoogle: $e');
          return GoogleResult(problem: _explain(e));
        }
      });

  Future<GoogleResult> _afterGoogle(
    UserCredential result, {
    required bool teacher,
  }) async {
    final user = result.user;
    if (user == null) return const GoogleResult();
    final isNew = result.additionalUserInfo?.isNewUser ?? false;
    if (isNew) {
      await _profile(user.uid).set({
        'email': user.email,
        'userName': user.displayName ?? 'Learner',
        'cefrLevel': 'A1',
        'role': 'student',
      }, SetOptions(merge: true));
      if (teacher) await ClassCodeService.registerAsTeacher(user.uid);
    }
    return GoogleResult(signedIn: true, isNew: isNew);
  }

  /// Finishes a sign-in that had to leave the page. Call once at start-up.
  Future<GoogleResult> handleGoogleRedirectResult() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final teacher = prefs.getBool(_pendingTeacher) ?? false;
      final result = await _auth.getRedirectResult();
      await prefs.remove(_pendingTeacher);
      return _afterGoogle(result, teacher: teacher);
    } catch (e) {
      debugPrint('handleGoogleRedirectResult: $e');
      return GoogleResult(problem: _explain(e));
    }
  }

  // ── Getting back in ────────────────────────────────────────────────────────

  /// Emails a link for choosing a new password. Only works for accounts that
  /// have an email address.
  Future<String?> sendPasswordEmail(String email) => _busy(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseException catch (e) {
      // Don't say whether an address has an account.
      if (e.code == 'user-not-found') return null;
      debugPrint('sendPasswordEmail: $e');
      return _explain(e);
    }
  });

  /// Gives a phone account a grown-up's email. Firebase sends a link to it,
  /// and the account moves to the email when the link is opened.
  Future<String?> addEmail({
    required String typed,
    required String password,
  }) => _busy(() async {
    final user = _auth.currentUser;
    final old = user?.email;
    if (user == null || old == null) return 'Sign in first.';
    final email = emailFrom(typed);
    if (email == null || isPhoneAccount(email)) return badEmail;
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: old, password: password.trim()),
      );
      await user.verifyBeforeUpdateEmail(email);
    } on FirebaseException catch (e) {
      debugPrint('addEmail: $e');
      if (_wrongDetails(e.code)) return 'The password is not right. Try again.';
      if (e.code == 'email-already-in-use') {
        return 'That email already has a ReadFlow account. Use another one.';
      }
      return _explain(e);
    }
    // Until the link is opened the made-up address still works, and signing in
    // tries both.
    if (isPhoneAccount(old)) {
      await _remember(phoneOf(old), email);
      await _savePhone(user.uid, phoneOf(old));
    }
    return null;
  });

  bool _has(String provider) =>
      _auth.currentUser?.providerData.any((p) => p.providerId == provider) ??
      false;
  bool get hasPassword => _has('password');
  bool get hasGoogle => _has('google.com');

  /// Adds a grown-up's Google account to a phone account, as a second way in.
  /// Returns null when it worked, or when the window was closed.
  Future<String?> addGoogle() => _busy(() async {
    try {
      await _auth.currentUser?.linkWithPopup(GoogleAuthProvider());
      await _auth.currentUser?.reload();
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return null;
      }
      debugPrint('addGoogle: $e');
      return e.code == 'popup-blocked'
          ? 'Your browser blocked the Google window. Allow pop-ups for '
              'ReadFlow and try again.'
          : _explain(e);
    }
  });

  /// Changes the password. Someone who came in with Google, because they
  /// forgot it, leaves [current] empty.
  Future<String?> changePassword({
    required String current,
    required String next,
  }) => _busy(() async {
    final user = _auth.currentUser;
    if (user == null) return 'Sign in first.';
    try {
      if (current.trim().isNotEmpty) {
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(
            email: user.email!,
            password: current.trim(),
          ),
        );
      }
      await user.updatePassword(next.trim());
      return null;
    } on FirebaseException catch (e) {
      debugPrint('changePassword: $e');
      return switch (e.code) {
        'invalid-credential' ||
        'wrong-password' => 'The old password is not right. Try again.',
        'requires-recent-login' => 'Type your old password as well.',
        _ => _explain(e),
      };
    }
  });
}
