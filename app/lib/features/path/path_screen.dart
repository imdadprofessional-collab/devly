import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/content_repository.dart';
import '../../data/models/lesson.dart';
import '../../state/progress_provider.dart';
import '../../theme/tokens.dart';
import '../../widgets/top_stat_bar.dart';

enum _Align { left, center, right }

class PathScreen extends ConsumerWidget {
  const PathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = DevlyPalette.dark;
    final progress = ref.watch(progressProvider);
    final unitAsync = ref.watch(activeUnitProvider);

    return Scaffold(
      backgroundColor: p.bg,
      appBar: TopStatBar(
        p: p,
        streakDays: progress.streakDays,
        xp: progress.xp,
        trackLabel: '${trackDisplayName(progress.track)} Path',
      ),
      body: unitAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Text('Could not load lessons: $e',
              style: TextStyle(color: p.textDim)),
        ),
        data: (unit) {
          final firstIncomplete = unit.lessons.indexWhere(
            (l) => !progress.completedLessonIds.contains(l.lessonId),
          );
          final currentIndex =
              firstIncomplete == -1 ? unit.lessons.length : firstIncomplete;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'UNIT 1 · ${unit.title.toUpperCase()}',
                    style: TextStyle(
                      fontFamily: monoFontFamily,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      color: p.textDim,
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < unit.lessons.length; i++)
                _PathNode(
                  p: p,
                  lesson: unit.lessons[i],
                  align: const [
                    _Align.center,
                    _Align.left,
                    _Align.right,
                    _Align.left,
                  ][i % 4],
                  state: i < currentIndex
                      ? _NodeState.done
                      : i == currentIndex
                          ? _NodeState.current
                          : _NodeState.locked,
                  onTap: i <= currentIndex
                      ? () => context.push('/lesson/${unit.lessons[i].lessonId}')
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

enum _NodeState { done, current, locked }

class _PathNode extends StatelessWidget {
  final DevlyPalette p;
  final Lesson lesson;
  final _Align align;
  final _NodeState state;
  final VoidCallback? onTap;

  const _PathNode({
    required this.p,
    required this.lesson,
    required this.align,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isProject = lesson.isProject;
    final size = isProject ? 64.0 : 54.0;

    Color bg;
    Color fg;
    Widget icon;
    switch (state) {
      case _NodeState.done:
        bg = p.mint;
        fg = p.mintInk;
        icon = Icon(Icons.check_rounded, color: fg);
        break;
      case _NodeState.current:
        bg = p.accent;
        fg = p.accentInk;
        icon = Icon(isProject ? Icons.emoji_events_rounded : Icons.play_arrow_rounded, color: fg);
        break;
      case _NodeState.locked:
        bg = p.surface2;
        fg = p.textDim;
        icon = Icon(Icons.lock_rounded, color: fg, size: 18);
        break;
    }

    final alignment = switch (align) {
      _Align.left => Alignment.centerLeft,
      _Align.center => Alignment.center,
      _Align.right => Alignment.centerRight,
    };
    final padding = switch (align) {
      _Align.left => const EdgeInsets.only(left: 40),
      _Align.center => EdgeInsets.zero,
      _Align.right => const EdgeInsets.only(right: 40),
    };

    return Padding(
      padding: EdgeInsets.only(bottom: 20, left: 16, right: 16).add(padding),
      child: Align(
        alignment: alignment,
        child: Tooltip(
          message: lesson.isProject
              ? lesson.projectTitle ?? lesson.prompt
              : lesson.prompt,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(color: p.bg, width: 3),
                boxShadow: state == _NodeState.current
                    ? [BoxShadow(color: p.accent.withValues(alpha: 0.25), blurRadius: 0, spreadRadius: 6)]
                    : null,
              ),
              alignment: Alignment.center,
              child: icon,
            ),
          ),
        ),
      ),
    );
  }
}
