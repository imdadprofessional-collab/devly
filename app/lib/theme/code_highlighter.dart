import 'package:flutter/material.dart';
import 'tokens.dart';

const _kKeywords = {
  'for', 'in', 'if', 'else', 'elif', 'def', 'return', 'while', 'import',
  'True', 'False', 'None', 'and', 'or', 'not', 'class', 'as', 'from',
};

const _kBuiltinFns = {
  'print', 'range', 'len', 'append', 'input', 'str', 'int', 'float', 'sum',
};

/// Minimal Python-flavored syntax highlighter — good enough for short
/// lesson snippets, not a general-purpose tokenizer.
List<InlineSpan> highlightPython(String code, DevlyPalette p, double size) {
  final base = TextStyle(
    fontFamily: monoFontFamily,
    fontSize: size,
    height: 1.7,
    color: p.text,
  );
  final kw = base.copyWith(color: p.sky);
  final fn = base.copyWith(color: p.accent);
  final str = base.copyWith(color: p.mint);
  final com = base.copyWith(color: p.textDim);
  final num = base.copyWith(color: p.mint);

  final spans = <InlineSpan>[];
  // Split across separate groups per quote style — a raw string can't
  // contain an escaped instance of its own delimiter quote character.
  final tokenRe = RegExp(
    r'(#.*$)' // 1: comment
    r"|('(?:[^'\\]|\\.)*')" // 2: single-quoted string
    r'|(' r'"(?:[^"\\]|\\.)*"' r')' // 3: double-quoted string
    r'|(\b\d+(\.\d+)?\b)' // 4: number
    r'|([A-Za-z_][A-Za-z0-9_]*)' // 6: identifier
    r'|([\s\S])', // 7: anything else, char by char — [\s\S] (not '.')
                   //    so newlines aren't silently dropped from the code.
    multiLine: true,
  );

  for (final m in tokenRe.allMatches(code)) {
    if (m.group(1) != null) {
      spans.add(TextSpan(text: m.group(1), style: com));
    } else if (m.group(2) != null) {
      spans.add(TextSpan(text: m.group(2), style: str));
    } else if (m.group(3) != null) {
      spans.add(TextSpan(text: m.group(3), style: str));
    } else if (m.group(4) != null) {
      spans.add(TextSpan(text: m.group(4), style: num));
    } else if (m.group(6) != null) {
      final word = m.group(6)!;
      if (_kKeywords.contains(word)) {
        spans.add(TextSpan(text: word, style: kw));
      } else if (_kBuiltinFns.contains(word)) {
        spans.add(TextSpan(text: word, style: fn));
      } else {
        spans.add(TextSpan(text: word, style: base));
      }
    } else {
      spans.add(TextSpan(text: m.group(7), style: base));
    }
  }
  return spans;
}
