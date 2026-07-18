import 'package:flutter/material.dart';
import 'tokens.dart';

const _kPythonKeywords = {
  'for', 'in', 'if', 'else', 'elif', 'def', 'return', 'while', 'import',
  'True', 'False', 'None', 'and', 'or', 'not', 'class', 'as', 'from',
};
const _kPythonBuiltins = {
  'print', 'range', 'len', 'append', 'input', 'str', 'int', 'float', 'sum',
};

const _kJsKeywords = {
  'const', 'let', 'var', 'function', 'if', 'else', 'for', 'while', 'return',
  'true', 'false', 'null', 'undefined', 'class', 'new', 'typeof', 'of', 'in',
  'export', 'import', 'default',
};
const _kJsBuiltins = {
  'console', 'log', 'push', 'length', 'map', 'filter', 'forEach', 'Math',
};

/// Dispatches to a language-appropriate tokenizer. `track` matches the
/// values in content_repository.dart ('python', 'javascript', 'html').
List<InlineSpan> highlightCode(
  String code,
  String track,
  DevlyPalette p,
  double size,
) {
  switch (track) {
    case 'javascript':
      return _highlightCLike(code, p, size,
          keywords: _kJsKeywords, builtins: _kJsBuiltins, commentPrefix: '//');
    case 'html':
      return _highlightMarkup(code, p, size);
    case 'python':
    default:
      return _highlightCLike(code, p, size,
          keywords: _kPythonKeywords,
          builtins: _kPythonBuiltins,
          commentPrefix: '#');
  }
}

/// Kept as a direct alias for call sites that only ever render Python —
/// [highlightCode] is the general entry point new code should use.
List<InlineSpan> highlightPython(String code, DevlyPalette p, double size) =>
    highlightCode(code, 'python', p, size);

/// Shared tokenizer for Python/JS-shaped languages: line comments, quoted
/// strings, numbers, identifiers (checked against keyword/builtin sets),
/// everything else passed through.
List<InlineSpan> _highlightCLike(
  String code,
  DevlyPalette p,
  double size, {
  required Set<String> keywords,
  required Set<String> builtins,
  required String commentPrefix,
}) {
  final base = TextStyle(
      fontFamily: monoFontFamily, fontSize: size, height: 1.7, color: p.text);
  final kw = base.copyWith(color: p.sky);
  final fn = base.copyWith(color: p.accent);
  final str = base.copyWith(color: p.mint);
  final com = base.copyWith(color: p.textDim);
  final numStyle = base.copyWith(color: p.mint);

  final escapedPrefix = RegExp.escape(commentPrefix);
  final spans = <InlineSpan>[];
  // Split across separate groups per quote style — a raw string can't
  // contain an escaped instance of its own delimiter quote character.
  final tokenRe = RegExp(
    '($escapedPrefix.*\$)' // 1: line comment
    r"|('(?:[^'\\]|\\.)*')" // 2: single-quoted string
    r'|(' r'"(?:[^"\\]|\\.)*"' r')' // 3: double-quoted string
    r'|(`(?:[^`\\]|\\.)*`)' // 4: backtick/template string
    r'|(\b\d+(\.\d+)?\b)' // 5: number
    r'|([A-Za-z_$][A-Za-z0-9_$]*)' // 7: identifier
    r'|([\s\S])', // 8: anything else, char by char — not '.', so
                   //    newlines aren't silently dropped from the code.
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
      spans.add(TextSpan(text: m.group(4), style: str));
    } else if (m.group(5) != null) {
      spans.add(TextSpan(text: m.group(5), style: numStyle));
    } else if (m.group(7) != null) {
      final word = m.group(7)!;
      if (keywords.contains(word)) {
        spans.add(TextSpan(text: word, style: kw));
      } else if (builtins.contains(word)) {
        spans.add(TextSpan(text: word, style: fn));
      } else {
        spans.add(TextSpan(text: word, style: base));
      }
    } else {
      spans.add(TextSpan(text: m.group(8), style: base));
    }
  }
  return spans;
}

/// Lightweight HTML/CSS tokenizer: tags in sky, attribute names in accent,
/// quoted attribute values / CSS strings in mint, comments dimmed. Good
/// enough for short lesson snippets, not a spec-accurate HTML parser.
List<InlineSpan> _highlightMarkup(String code, DevlyPalette p, double size) {
  final base = TextStyle(
      fontFamily: monoFontFamily, fontSize: size, height: 1.7, color: p.text);
  final tag = base.copyWith(color: p.sky);
  final attr = base.copyWith(color: p.accent);
  final str = base.copyWith(color: p.mint);
  final com = base.copyWith(color: p.textDim);

  final spans = <InlineSpan>[];
  final tokenRe = RegExp(
    r'(<!--[\s\S]*?-->)' // 1: HTML comment
    r'|(</?[A-Za-z][A-Za-z0-9-]*)' // 2: opening tag name (with < or </)
    r'|([A-Za-z-]+(?=\s*=))' // 3: attribute name
    r'|("(?:[^"\\]|\\.)*"|' r"'(?:[^'\\]|\\.)*')" // 4: quoted value
    r'|([A-Za-z_-][A-Za-z0-9_-]*(?=\s*[:{]))' // 5: CSS property/selector-ish word
    r'|([\s\S])', // 6: anything else, char by char
    multiLine: true,
  );

  for (final m in tokenRe.allMatches(code)) {
    if (m.group(1) != null) {
      spans.add(TextSpan(text: m.group(1), style: com));
    } else if (m.group(2) != null) {
      spans.add(TextSpan(text: m.group(2), style: tag));
    } else if (m.group(3) != null) {
      spans.add(TextSpan(text: m.group(3), style: attr));
    } else if (m.group(4) != null) {
      spans.add(TextSpan(text: m.group(4), style: str));
    } else if (m.group(5) != null) {
      spans.add(TextSpan(text: m.group(5), style: attr));
    } else {
      spans.add(TextSpan(text: m.group(6), style: base));
    }
  }
  return spans;
}
