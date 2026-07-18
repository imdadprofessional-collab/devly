import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'models/lesson.dart';

/// Loads lesson content from the bundled JSON assets (see
/// assets/content/ and the schema in docs/03-tech-architecture.md).
/// Swapping this for a networked content service later is a drop-in
/// change — screens only depend on [LessonUnit]/[Lesson].
class ContentRepository {
  Future<LessonUnit> loadUnit(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return LessonUnit.fromJson(json);
  }
}

const pythonBasicsUnit1Path = 'assets/content/python_basics_unit1.json';
