import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/progress_provider.dart';
import '../../theme/tokens.dart';

/// Demo leaderboard data — real ranks need the backend's user/progress
/// service (docs/03-tech-architecture.md) once accounts exist.
class RanksScreen extends ConsumerWidget {
  const RanksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = DevlyPalette.dark;
    final xp = ref.watch(progressProvider).xp;
    final rows = [
      ('Rafiq', 2410),
      ('You', xp),
      ('Farhana', 1988),
      ('Tanvir', 1740),
      ('Nadia', 1602),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Friends leaderboard')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: rows.length,
        separatorBuilder: (_, _) => Divider(color: p.border, height: 1),
        itemBuilder: (context, i) {
          final r = rows[i];
          final isYou = r.$1 == 'You';
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Text('${i + 1}',
                      style: TextStyle(
                          fontFamily: monoFontFamily,
                          color: p.textDim,
                          fontSize: 12)),
                ),
                Expanded(
                  child: Text(r.$1,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isYou ? p.accent : p.text)),
                ),
                Text('${r.$2}',
                    style: TextStyle(
                        fontFamily: monoFontFamily,
                        fontSize: 12,
                        color: p.textDim)),
              ],
            ),
          );
        },
      ),
    );
  }
}
