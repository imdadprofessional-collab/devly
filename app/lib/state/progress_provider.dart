import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/content_repository.dart';
import '../data/models/lesson.dart';

/// In-memory progress state for this build. Once the backend from
/// docs/03-tech-architecture.md (Firebase/Supabase) is wired up, this
/// notifier's mutating methods stay the same — only the persistence
/// underneath changes.
class ProgressState {
  final String? track;
  final int? dailyGoalMinutes;
  final int xp;
  final int streakDays;
  final Set<String> completedLessonIds;

  const ProgressState({
    this.track,
    this.dailyGoalMinutes,
    this.xp = 0,
    this.streakDays = 12, // seeded demo streak, matches UI/UX concept
    this.completedLessonIds = const {},
  });

  ProgressState copyWith({
    String? track,
    int? dailyGoalMinutes,
    int? xp,
    int? streakDays,
    Set<String>? completedLessonIds,
  }) {
    return ProgressState(
      track: track ?? this.track,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
    );
  }
}

class ProgressNotifier extends Notifier<ProgressState> {
  @override
  ProgressState build() => const ProgressState(xp: 2140);

  void selectTrack(String track) {
    state = state.copyWith(track: track);
  }

  void setDailyGoal(int minutes) {
    state = state.copyWith(dailyGoalMinutes: minutes);
  }

  void completeLesson(Lesson lesson) {
    if (state.completedLessonIds.contains(lesson.lessonId)) return;
    state = state.copyWith(
      xp: state.xp + lesson.xp,
      completedLessonIds: {...state.completedLessonIds, lesson.lessonId},
    );
  }

  bool isCompleted(String lessonId) =>
      state.completedLessonIds.contains(lessonId);
}

final progressProvider = NotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);

/// Unit 1 content for whichever track is currently selected (defaults to
/// Python before onboarding sets one). Path/lesson/certificate screens all
/// watch this instead of a single hardcoded track.
final activeUnitProvider = FutureProvider<LessonUnit>((ref) {
  final track = ref.watch(progressProvider.select((s) => s.track));
  return ContentRepository().loadUnit(contentPathForTrack(track));
});
