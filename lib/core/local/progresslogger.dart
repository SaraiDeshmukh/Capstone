import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:first_app/core/local/user_session.dart';

Future<void> logActivityProgress({
  required String activity,
  required String category,
  required int wpm,
  required int correct,
  required int total,
  required String level,
}) async {
  final uid = UserSession.uid;

  if (uid == null) return;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('progress')
      .add({
    'uid': uid,
    'activity': activity,
    'category': category,
    'wpm': wpm,
    'correct': correct,
    'total': total,
    'accuracy': total > 0 ? correct / total : 0.0,
    'level': level,
    'timestamp': Timestamp.now(),
  });
}
