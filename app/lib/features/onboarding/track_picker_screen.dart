import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../state/progress_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';

class _TrackOption {
  final String id;
  final String label;
  final String desc;
  final String chip;
  final Color chipColor;
  final bool comingSoon;

  const _TrackOption(this.id, this.label, this.desc, this.chip, this.chipColor,
      {this.comingSoon = false});
}

// SQL has no lesson content yet (docs/01-product-strategy.md Phase 2) — kept
// visible so the roadmap is honest, but disabled so picking it can't land on
// a track label that doesn't match the (Python) content it would fall back to.
const _tracks = [
  _TrackOption('python', 'Python', 'Automation, data, backend basics', 'Py', Color(0xFF2D6FE0)),
  _TrackOption('javascript', 'JavaScript', 'Interactive websites & apps', 'JS', Color(0xFFA5760A)),
  _TrackOption('html', 'HTML & CSS', 'Build your first web page', '</>', Color(0xFFD1402F)),
  _TrackOption('sql', 'SQL', 'Query & shape real data', 'DB', Color(0xFF0B8F79),
      comingSoon: true),
];

class TrackPickerScreen extends ConsumerStatefulWidget {
  const TrackPickerScreen({super.key});

  @override
  ConsumerState<TrackPickerScreen> createState() => _TrackPickerScreenState();
}

class _TrackPickerScreenState extends ConsumerState<TrackPickerScreen> {
  String _selected = 'python';

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.light;
    return Theme(
      data: buildDevlyTheme(p, Brightness.light),
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProgressDots(active: 1, total: 4, p: p),
                const SizedBox(height: 8),
                Text('What do you want to build?',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: p.text)),
                const SizedBox(height: 4),
                Text('Pick a track to start — you can add more later.',
                    style: TextStyle(fontSize: 13.5, color: p.textDim)),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    itemCount: _tracks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final t = _tracks[i];
                      final selected = t.id == _selected;
                      return Opacity(
                        opacity: t.comingSoon ? 0.5 : 1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(DevlyRadius.lg),
                          onTap: t.comingSoon
                              ? null
                              : () => setState(() => _selected = t.id),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: selected
                                  ? p.accent.withValues(alpha: 0.1)
                                  : p.surface,
                              borderRadius: BorderRadius.circular(DevlyRadius.lg),
                              border: Border.all(
                                color: selected ? p.accent : p.border,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: t.chipColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Text(t.chip,
                                      style: TextStyle(
                                          fontFamily: monoFontFamily,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                          color: t.chipColor)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.label,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                              color: p.text)),
                                      Text(t.desc,
                                          style: TextStyle(
                                              fontSize: 12, color: p.textDim)),
                                    ],
                                  ),
                                ),
                                if (t.comingSoon)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: p.surface2,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text('Soon',
                                        style: TextStyle(
                                            fontFamily: monoFontFamily,
                                            fontSize: 10,
                                            color: p.textDim)),
                                  )
                                else if (selected)
                                  Icon(Icons.check_circle_rounded,
                                      color: p.accent, size: 22),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(progressProvider.notifier).selectTrack(_selected);
                    context.go('/goal');
                  },
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int active;
  final int total;
  final DevlyPalette p;
  const _ProgressDots({required this.active, required this.total, required this.p});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        return Container(
          margin: const EdgeInsets.only(right: 6),
          width: 22,
          height: 4,
          decoration: BoxDecoration(
            color: i < active ? p.accent : p.surface2,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
