import 'package:flutter/material.dart';
import '../theme/tokens.dart';
import 'pill.dart';

class TopStatBar extends StatelessWidget implements PreferredSizeWidget {
  final DevlyPalette p;
  final int streakDays;
  final int xp;
  final String trackLabel;

  const TopStatBar({
    super.key,
    required this.p,
    required this.streakDays,
    required this.xp,
    required this.trackLabel,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.local_fire_department, size: 18, color: p.coral),
            const SizedBox(width: 4),
            Text('$streakDays',
                style: TextStyle(
                    fontFamily: monoFontFamily,
                    fontWeight: FontWeight.w600,
                    color: p.text)),
            const SizedBox(width: 16),
            Icon(Icons.star_rounded, size: 18, color: p.accent),
            const SizedBox(width: 4),
            Text(xp.toString(),
                style: TextStyle(
                    fontFamily: monoFontFamily,
                    fontWeight: FontWeight.w600,
                    color: p.text)),
            const Spacer(),
            Pill(label: trackLabel, tone: PillTone.accent, p: p),
          ],
        ),
      ),
    );
  }
}
