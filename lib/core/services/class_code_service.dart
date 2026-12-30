import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ClassCodeService
//
// Manages the teacher ↔ student pairing system:
//  • Teachers get a unique 6-char class code stored on their Firestore doc.
//  • Students store that code on their own doc to link themselves to the class.
//  • The educator dashboard streams all student docs that share the teacher's code.
// ─────────────────────────────────────────────────────────────────────────────

class ClassCodeService {
  ClassCodeService._();

  static final _db = FirebaseFirestore.instance;

  // Alphabet deliberately excludes 0/O and 1/I to avoid visual confusion.
  static const _chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  // ── Code generation ─────────────────────────────────────────────────────────

  static String _generate() {
    final rng = Random.secure();
    return List.generate(6, (_) => _chars[rng.nextInt(_chars.length)]).join();
  }

  // ── Teacher operations ──────────────────────────────────────────────────────

  /// Turns [uid] into a teacher account and returns their class code.
  ///
  /// A teacher who already has a code keeps it. A learner who had joined a
  /// class gets a new one, because the code on their account belongs to their
  /// teacher.
  static Future<String> registerAsTeacher(String uid) async {
    final me = _db.collection('users').doc(uid);
    final data = (await me.get()).data();
    final existing = data?['classCode'] as String?;

    if (existing != null && existing.isNotEmpty) {
      final owners =
          await _db
              .collection('users')
              .where('role', isEqualTo: 'teacher')
              .where('classCode', isEqualTo: existing)
              .limit(2)
              .get();
      final someoneElses = owners.docs.any((d) => d.id != uid);
      if (!someoneElses) {
        if (data?['role'] != 'teacher') await me.update({'role': 'teacher'});
        return existing;
      }
    }

    final code = _generate();
    await me.update({'role': 'teacher', 'classCode': code});
    return code;
  }

  /// Returns the teacher's own class code, or null if the user is not a teacher
  /// or has not been assigned a code yet.
  static Future<String?> getMyCode(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    if (data?['role'] == 'teacher') return data?['classCode'] as String?;
    return null;
  }

  // ── Student operations ──────────────────────────────────────────────────────

  /// Links [uid] to the class identified by [code].
  /// Returns true on success, false if the code doesn't exist.
  static Future<bool> joinClass(String uid, String code) async {
    final upper = code.trim().toUpperCase();

    // Verify the code belongs to a teacher.
    final q =
        await _db
            .collection('users')
            .where('role', isEqualTo: 'teacher')
            .where('classCode', isEqualTo: upper)
            .limit(1)
            .get();

    if (q.docs.isEmpty) return false;

    await _db.collection('users').doc(uid).update({
      'classCode': upper,
      'role': 'student',
    });
    return true;
  }

  /// Removes a student from their current class.
  static Future<void> leaveClass(String uid) async {
    await _db.collection('users').doc(uid).update({
      'classCode': FieldValue.delete(),
    });
  }

  // ── Educator dashboard data ─────────────────────────────────────────────────

  /// Live stream of all student documents whose classCode matches [classCode].
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchStudents(
    String classCode,
  ) {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'student')
        .where('classCode', isEqualTo: classCode)
        .snapshots();
  }

  /// Fetches the [limit] most-recent progress records for a student.
  static Future<List<Map<String, dynamic>>> getStudentProgress(
    String uid, {
    int limit = 20,
  }) async {
    final snap =
        await _db
            .collection('users')
            .doc(uid)
            .collection('progress')
            .orderBy('timestamp', descending: true)
            .limit(limit)
            .get();

    return snap.docs.map((d) => d.data()).toList();
  }

  /// Aggregates a student's progress: total activities, average accuracy,
  /// and the set of CEFR levels they have attempted.
  static Future<StudentSummary> getStudentSummary(String uid) async {
    final records = await getStudentProgress(uid, limit: 100);
    if (records.isEmpty) {
      return const StudentSummary(
        totalActivities: 0,
        avgAccuracy: 0,
        levels: {},
      );
    }

    final accuracies =
        records.map((r) => (r['accuracy'] as num?)?.toDouble() ?? 0.0).toList();
    final avg = accuracies.reduce((a, b) => a + b) / accuracies.length;
    final levels =
        records
            .map((r) => r['level'] as String? ?? '')
            .where((l) => l.isNotEmpty)
            .toSet();

    return StudentSummary(
      totalActivities: records.length,
      avgAccuracy: avg,
      levels: levels,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data classes
// ─────────────────────────────────────────────────────────────────────────────

class StudentSummary {
  final int totalActivities;
  final double avgAccuracy;
  final Set<String> levels;

  const StudentSummary({
    required this.totalActivities,
    required this.avgAccuracy,
    required this.levels,
  });

  String get accuracyPct => '${(avgAccuracy * 100).round()}%';
}
