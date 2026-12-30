import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:first_app/core/local/user_session.dart';

// ─── Retry constants ──────────────────────────────────────────────────────────
const int _kMaxRetries = 3;
const String _kQueueKey = 'progressLogQueue';

// ─── Public API ───────────────────────────────────────────────────────────────

/// Logs a completed activity to Firestore with automatic retry.
///
/// Strategy:
/// 1. Try up to [_kMaxRetries] times with exponential back-off (500 ms, 1 s, 2 s).
/// 2. On final failure, persist the payload to SharedPreferences under
///    [_kQueueKey] so it can be flushed the next time a write succeeds.
///
/// Call [flushPendingLogs] from app startup (after auth) to drain the queue.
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

  final payload = {
    'uid': uid,
    'activity': activity,
    'category': category,
    'wpm': wpm,
    'correct': correct,
    'total': total,
    'accuracy': total > 0 ? correct / total : 0.0,
    'level': level,
    // Store as ISO string so we can re-parse when flushing from the queue.
    'timestamp': DateTime.now().toIso8601String(),
  };

  final success = await _writeWithRetry(uid, payload);
  if (!success) {
    await _enqueue(payload);
  }
}

/// Flushes any progress records that failed to write during a previous session.
/// Should be called once after the user is authenticated (e.g. in UserSession.init).
Future<void> flushPendingLogs() async {
  final prefs = await SharedPreferences.getInstance();
  final queued = prefs.getStringList(_kQueueKey) ?? [];
  if (queued.isEmpty) return;

  final uid = UserSession.uid;
  if (uid == null) return;

  final remaining = <String>[];
  for (final raw in queued) {
    try {
      final payload = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      if (payload['uid'] != uid) {
        // Another learner's record on a shared device: keep it for them.
        remaining.add(raw);
        continue;
      }
      final ok = await _writeWithRetry(uid, payload);
      if (!ok) remaining.add(raw);
    } catch (e) {
      debugPrint(
        'flushPendingLogs: could not parse queued entry, dropping. $e',
      );
    }
  }

  if (remaining.isEmpty) {
    await prefs.remove(_kQueueKey);
  } else {
    await prefs.setStringList(_kQueueKey, remaining);
  }
}

// ─── Internals ────────────────────────────────────────────────────────────────

Future<bool> _writeWithRetry(String uid, Map<String, dynamic> payload) async {
  for (int attempt = 1; attempt <= _kMaxRetries; attempt++) {
    try {
      // Convert the ISO timestamp back to a Firestore Timestamp.
      final ts =
          payload['timestamp'] is String
              ? Timestamp.fromDate(
                DateTime.parse(payload['timestamp'] as String),
              )
              : Timestamp.now();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('progress')
          .add({...payload, 'timestamp': ts});

      return true; // ✓ written
    } catch (e) {
      debugPrint(
        'logActivityProgress: attempt $attempt/$_kMaxRetries failed '
        'for "${payload['activity']}". $e',
      );
      if (attempt < _kMaxRetries) {
        // Exponential back-off: 500 ms, 1 000 ms, 2 000 ms …
        await Future.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
  }
  return false; // all retries exhausted
}

Future<void> _enqueue(Map<String, dynamic> payload) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final queued = prefs.getStringList(_kQueueKey) ?? [];
    queued.add(jsonEncode(payload));
    await prefs.setStringList(_kQueueKey, queued);
    debugPrint('logActivityProgress: write failed — queued for next session.');
  } catch (e) {
    // If even local persistence fails there is nothing safe left to do.
    debugPrint('logActivityProgress: could not queue failed write. $e');
  }
}
