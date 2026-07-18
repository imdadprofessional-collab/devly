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
const javascriptBasicsUnit1Path = 'assets/content/javascript_basics_unit1.json';
const htmlCssBasicsUnit1Path = 'assets/content/html_css_basics_unit1.json';

/// SQL is on the roadmap (docs/01-product-strategy.md, Phase 2) but has no
/// content yet, so it isn't in this map — [contentPathForTrack] falls back
/// to Python for any unknown/unbuilt track.
const _trackContentPaths = {
  'python': pythonBasicsUnit1Path,
  'javascript': javascriptBasicsUnit1Path,
  'html': htmlCssBasicsUnit1Path,
};

String contentPathForTrack(String? track) =>
    _trackContentPaths[track] ?? pythonBasicsUnit1Path;

const _trackDisplayNames = {
  'python': 'Python',
  'javascript': 'JavaScript',
  'html': 'HTML & CSS',
  'sql': 'SQL',
};

String trackDisplayName(String? track) =>
    _trackDisplayNames[track] ?? 'Python';
