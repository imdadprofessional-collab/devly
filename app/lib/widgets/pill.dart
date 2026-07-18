import 'package:flutter/material.dart';
import '../theme/tokens.dart';

enum PillTone { plain, accent, mint }

class Pill extends StatelessWidget {
  final String label;
  final PillTone tone;
  final DevlyPalette p;
  final IconData? icon;

  const Pill({
    super.key,
    required this.label,
    required this.p,
    this.tone = PillTone.plain,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (tone) {
      case PillTone.accent:
        bg = p.accent.withValues(alpha: 0.16);
        fg = p.accent;
        break;
      case PillTone.mint:
        bg = p.mint.withValues(alpha: 0.16);
        fg = p.mint;
        break;
      case PillTone.plain:
        bg = p.surface2;
        fg = p.textDim;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DevlyRadius.pill),
        border: tone == PillTone.plain ? Border.all(color: p.border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: monoFontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
