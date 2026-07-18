import 'package:cloud_firestore/cloud_firestore.dart';
import '../../state/progress_provider.dart' show ProgressState;

/// Firestore-backed mirror of [ProgressState], per the `users/{uid}` data
/// model in docs/03-tech-architecture.md §1. `ProgressNotifier` in
/// state/progress_provider.dart is the in-memory source of truth today;
/// once a real Firebase project exists, wire this in by having
/// `ProgressNotifier`'s mutating methods also call the matching method
/// here (write-through), and seed `build()` from [watch] instead of a
/// hardcoded default — see README.md in this directory.
///
/// `completeLesson` runs as a transaction specifically so two devices
/// completing the same lesson near-simultaneously can't double-award XP —
/// the equivalent guard already exists client-side in
/// `ProgressNotifier.completeLesson`, this is the server-side version of
/// the same invariant.
class CloudProgressRepository {
  CloudProgressRepository({required this.uid, FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(uid);

  Stream<ProgressState> watch() {
    return _userDoc.snapshots().map((snapshot) {
      final data = snapshot.data() ?? const <String, dynamic>{};
      final completedLessons =
          (data['completedLessons'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
      return ProgressState(
        track: data['selectedTrack'] as String?,
        dailyGoalMinutes: data['dailyGoalMinutes'] as int?,
        xp: (data['xp'] as int?) ?? 0,
        streakDays: (data['streakDays'] as int?) ?? 0,
        completedLessonIds: completedLessons.keys.toSet(),
      );
    });
  }

  Future<void> ensureDocument() => _userDoc.set(
        {'createdAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );

  Future<void> selectTrack(String track) => _userDoc.set(
        {'selectedTrack': track},
        SetOptions(merge: true),
      );

  Future<void> setDailyGoal(int minutes) => _userDoc.set(
        {'dailyGoalMinutes': minutes},
        SetOptions(merge: true),
      );

  Future<void> completeLesson({
    required String lessonId,
    required int xp,
  }) {
    return _db.runTransaction((tx) async {
      final snapshot = await tx.get(_userDoc);
      final data = snapshot.data() ?? const <String, dynamic>{};
      final completedLessons = Map<String, dynamic>.from(
        data['completedLessons'] as Map? ?? const <String, dynamic>{},
      );
      if (completedLessons.containsKey(lessonId)) {
        return; // already awarded — matches ProgressNotifier's guard
      }
      completedLessons[lessonId] = xp;
      final currentXp = (data['xp'] as int?) ?? 0;
      tx.set(
        _userDoc,
        {'completedLessons': completedLessons, 'xp': currentXp + xp},
        SetOptions(merge: true),
      );
    });
  }
}
