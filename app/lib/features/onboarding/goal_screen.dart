import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/content_repository.dart';
import '../../state/progress_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';

class GoalScreen extends ConsumerStatefulWidget {
  const GoalScreen({super.key});

  @override
  ConsumerState<GoalScreen> createState() => _GoalScreenState();
}

const _goals = [
  (5, 'Casual'),
  (10, 'Regular'),
  (15, 'Serious'),
  (20, 'Intense'),
];

class _GoalScreenState extends ConsumerState<GoalScreen> {
  int _selected = 10;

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
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                Text('How much time a day?',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: p.text)),
                const SizedBox(height: 4),
                Text(
                    "We'll size lessons to fit — you can change this anytime.",
                    style: TextStyle(fontSize: 13.5, color: p.textDim)),
                const SizedBox(height: 20),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  children: _goals.map((g) {
                    final selected = g.$1 == _selected;
                    return InkWell(
                      borderRadius: BorderRadius.circular(DevlyRadius.lg),
                      onTap: () => setState(() => _selected = g.$1),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? p.mint.withValues(alpha: 0.1)
                              : p.surface,
                          borderRadius: BorderRadius.circular(DevlyRadius.lg),
                          border: Border.all(
                            color: selected ? p.mint : p.border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${g.$1}',
                                style: TextStyle(
                                    fontFamily: monoFontFamily,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20,
                                    color: p.text)),
                            Text(g.$2,
                                style: TextStyle(
                                    fontSize: 11, color: p.textDim)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.local_fire_department,
                            color: p.coral, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                  fontSize: 12, color: p.textDim, height: 1.4),
                              children: [
                                TextSpan(
                                    text:
                                        '$_selected min/day gets most learners through '),
                                TextSpan(
                                    text:
                                        '${trackDisplayName(ref.watch(progressProvider).track)} Basics',
                                    style: TextStyle(
                                        color: p.text,
                                        fontWeight: FontWeight.w600)),
                                const TextSpan(text: ' in 3 weeks.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(progressProvider.notifier).setDailyGoal(_selected);
                    context.go('/home');
                  },
                  child: const Text('Start learning'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
