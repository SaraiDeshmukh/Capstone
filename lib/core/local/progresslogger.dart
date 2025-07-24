import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> logActivityProgress({
  required String activity,
  required String category,
  required int wpm,
  required int correct,
  required int total,
  required String level,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('progress')
      .add({
    'uid': user.uid,
    'activity': activity,
    'category': category,
    'wpm': wpm,
    'correct': correct,
    'total': total,
    'level': level,
    'timestamp': Timestamp.now(),
  });
}
