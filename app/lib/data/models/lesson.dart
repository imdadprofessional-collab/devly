class LessonBlank {
  final String answer;
  final List<String> distractors;

  const LessonBlank({required this.answer, required this.distractors});

  factory LessonBlank.fromJson(Map<String, dynamic> json) => LessonBlank(
        answer: json['answer'] as String,
        distractors: (json['distractors'] as List).cast<String>(),
      );

  /// Answer + distractors, shuffled deterministically by content order
  /// (kept stable so the UI doesn't reshuffle on rebuild).
  List<String> get options => [answer, ...distractors];
}

class Lesson {
  final String lessonId;
  final String type; // 'fill_blank' | 'project'
  final String prompt;
  final String starterCode;
  final LessonBlank? blank;
  final String expectedOutput;
  final String hint;
  final int xp;
  final String? projectTitle;

  const Lesson({
    required this.lessonId,
    required this.type,
    required this.prompt,
    required this.starterCode,
    required this.blank,
    required this.expectedOutput,
    required this.hint,
    required this.xp,
    this.projectTitle,
  });

  bool get isProject => type == 'project';

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
        lessonId: json['lesson_id'] as String,
        type: json['type'] as String,
        prompt: json['prompt'] as String,
        starterCode: json['starter_code'] as String,
        blank: json['blank'] == null
            ? null
            : LessonBlank.fromJson(json['blank'] as Map<String, dynamic>),
        expectedOutput: json['expected_output'] as String,
        hint: json['hint'] as String,
        xp: json['xp'] as int,
        projectTitle: json['project_title'] as String?,
      );
}

class LessonUnit {
  final String unitId;
  final String track;
  final String title;
  final String description;
  final List<String> tags;
  final List<Lesson> lessons;

  const LessonUnit({
    required this.unitId,
    required this.track,
    required this.title,
    required this.description,
    required this.tags,
    required this.lessons,
  });

  factory LessonUnit.fromJson(Map<String, dynamic> json) => LessonUnit(
        unitId: json['unit_id'] as String,
        track: json['track'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        tags: (json['tags'] as List?)?.cast<String>() ?? const [],
        lessons: (json['lessons'] as List)
            .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
