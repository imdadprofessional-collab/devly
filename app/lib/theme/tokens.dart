import 'package:flutter/material.dart';

/// Design tokens ported from the UI/UX concept (design/ui-ux-concept.html).
/// Two palettes: `dark` is the primary "IDE" look used past onboarding,
/// `light` is used for the onboarding flow only. Semantic accents (mint,
/// coral, sky) stay constant in hue across both so state stays readable.
class DevlyPalette {
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color text;
  final Color textDim;
  final Color accent;
  final Color accentInk;
  final Color mint;
  final Color mintInk;
  final Color coral;
  final Color sky;

  const DevlyPalette({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.text,
    required this.textDim,
    required this.accent,
    required this.accentInk,
    required this.mint,
    required this.mintInk,
    required this.coral,
    required this.sky,
  });

  static const dark = DevlyPalette(
    bg: Color(0xFF0F1420),
    surface: Color(0xFF171E2E),
    surface2: Color(0xFF212B40),
    border: Color(0xFF2B3650),
    text: Color(0xFFEDF1F9),
    textDim: Color(0xFF8D96AF),
    accent: Color(0xFFFFB238),
    accentInk: Color(0xFF241804),
    mint: Color(0xFF5EEAD4),
    mintInk: Color(0xFF04211C),
    coral: Color(0xFFFF6B5B),
    sky: Color(0xFF7DB2FF),
  );

  static const light = DevlyPalette(
    bg: Color(0xFFFAF8F3),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF1EEE5),
    border: Color(0xFFE3DFD3),
    text: Color(0xFF1B2233),
    textDim: Color(0xFF6B7185),
    accent: Color(0xFFC97A00),
    accentInk: Color(0xFFFFFFFF),
    mint: Color(0xFF0B8F79),
    mintInk: Color(0xFFFFFFFF),
    coral: Color(0xFFD1402F),
    sky: Color(0xFF2D6FE0),
  );
}

class DevlyRadius {
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 18.0;
  static const pill = 999.0;
}

class DevlySpace {
  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

const displayFontFamily = 'Sora';
const monoFontFamily = 'JBMono';
