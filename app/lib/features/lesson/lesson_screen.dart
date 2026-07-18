import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/lesson.dart';
import '../../state/progress_provider.dart';
import '../../theme/code_highlighter.dart';
import '../../theme/tokens.dart';

class LessonScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const LessonScreen({super.key, required this.lessonId});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  String? _selectedOption;
  bool _checked = false;
  bool _correct = false;
  bool _ran = false;

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.dark;
    final unitAsync = ref.watch(activeUnitProvider);

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Lesson')),
      body: unitAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('$e')),
        data: (unit) {
          final index =
              unit.lessons.indexWhere((l) => l.lessonId == widget.lessonId);
          final lesson = unit.lessons[index];
          final progressFraction = (index + 1) / unit.lessons.length;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressFraction,
                    minHeight: 6,
                    backgroundColor: p.surface2,
                    valueColor: AlwaysStoppedAnimation(p.accent),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                Text(lesson.prompt,
                    style: TextStyle(
                        fontSize: 14.5, color: p.textDim, height: 1.4)),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(DevlyRadius.md),
                  ),
                  child: lesson.isProject
                      ? RichText(
                          text: TextSpan(
                              children: highlightCode(
                                  lesson.starterCode, unit.track, p, 12.5)))
                      : _BlankCode(
                          lesson: lesson,
                          track: unit.track,
                          p: p,
                          selected: _selectedOption),
                ),
                if (!lesson.isProject) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final opt in lesson.blank!.options)
                        ChoiceChip(
                          label: Text(opt,
                              style: const TextStyle(fontFamily: monoFontFamily)),
                          selected: _selectedOption == opt,
                          onSelected: _checked && _correct
                              ? null
                              : (_) => setState(() {
                                    _selectedOption = opt;
                                    _checked = false;
                                  }),
                          selectedColor: p.accent.withValues(alpha: 0.25),
                          backgroundColor: p.surface2,
                          labelStyle: TextStyle(
                              color: _selectedOption == opt ? p.accent : p.text),
                          side: BorderSide(color: p.border),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                if (_checked || (lesson.isProject && _ran))
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF05070C),
                      borderRadius: BorderRadius.circular(DevlyRadius.sm),
                    ),
                    child: Text(
                      lesson.isProject || _correct
                          ? lesson.expectedOutput
                          : lesson.hint,
                      style: TextStyle(
                        fontFamily: monoFontFamily,
                        fontSize: 12,
                        height: 1.5,
                        color: lesson.isProject || _correct
                            ? const Color(0xFF7EE6C4)
                            : p.coral,
                      ),
                    ),
                  ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _buildActionButton(context, lesson, p),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, Lesson lesson, DevlyPalette p) {
    final notifier = ref.read(progressProvider.notifier);

    if (lesson.isProject) {
      if (!_ran) {
        return ElevatedButton.icon(
          onPressed: () => setState(() => _ran = true),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Run'),
        );
      }
      return ElevatedButton(
        onPressed: () {
          notifier.completeLesson(lesson);
          context.pushReplacement('/certificate/${lesson.lessonId}');
        },
        style: ElevatedButton.styleFrom(backgroundColor: p.mint, foregroundColor: p.mintInk),
        child: const Text('Finish unit'),
      );
    }

    if (_checked && _correct) {
      return ElevatedButton(
        onPressed: () {
          notifier.completeLesson(lesson);
          context.pop();
        },
        style: ElevatedButton.styleFrom(backgroundColor: p.mint, foregroundColor: p.mintInk),
        child: Text('Continue · +${lesson.xp} XP'),
      );
    }

    return ElevatedButton(
      onPressed: _selectedOption == null
          ? null
          : () => setState(() {
                _checked = true;
                _correct = _selectedOption == lesson.blank!.answer;
              }),
      child: const Text('Check'),
    );
  }
}

/// Renders starter_code with the "___" marker swapped for an interactive
/// blank chip, keeping syntax highlighting on the surrounding code.
class _BlankCode extends StatelessWidget {
  final Lesson lesson;
  final String track;
  final DevlyPalette p;
  final String? selected;
  const _BlankCode(
      {required this.lesson,
      required this.track,
      required this.p,
      required this.selected});

  @override
  Widget build(BuildContext context) {
    final parts = lesson.starterCode.split('___');
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      spans.addAll(highlightCode(parts[i], track, p, 13));
      if (i != parts.length - 1) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            decoration: BoxDecoration(
              color: p.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: p.accent, width: 1.4, style: BorderStyle.solid),
            ),
            child: Text(
              selected ?? '___',
              style: TextStyle(
                  fontFamily: monoFontFamily, fontSize: 13, color: p.accent),
            ),
          ),
        ));
      }
    }
    return RichText(text: TextSpan(children: spans));
  }
}
