import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devly_app/theme/code_highlighter.dart';
import 'package:devly_app/theme/tokens.dart';

String _plainText(List<InlineSpan> spans) => spans
    .map((s) => s is TextSpan ? (s.text ?? '') : '')
    .join();

Color? _colorOf(List<InlineSpan> spans, String text) {
  for (final s in spans) {
    if (s is TextSpan && s.text == text) return s.style?.color;
  }
  return null;
}

void main() {
  final p = DevlyPalette.dark;

  test('python: newlines survive highlighting (regression for [\\s\\S] fix)', () {
    const code = 'def total(cart):\n    return sum(cart)';
    final spans = highlightCode(code, 'python', p, 12);
    expect(_plainText(spans), code);
  });

  test('python: keywords and builtins get distinct colors', () {
    final spans = highlightCode('for item in groceries:\n    print(item)',
        'python', p, 12);
    expect(_colorOf(spans, 'for'), p.sky);
    expect(_colorOf(spans, 'print'), p.accent);
    expect(_colorOf(spans, 'item'), p.text);
  });

  test('javascript: console.log and template literals highlight correctly', () {
    const code = 'console.log(`Hi, \${name}!`);';
    final spans = highlightCode(code, 'javascript', p, 12);
    expect(_plainText(spans), code);
    expect(_colorOf(spans, 'console'), p.accent);
    expect(_colorOf(spans, 'log'), p.accent);
    expect(_colorOf(spans, '`Hi, \${name}!`'), p.mint);
  });

  test('javascript: const/let keywords colored, identifiers are not', () {
    final spans = highlightCode('const pi = 3.14;', 'javascript', p, 12);
    expect(_colorOf(spans, 'const'), p.sky);
    expect(_colorOf(spans, 'pi'), p.text);
  });

  test('html: tag names and quoted attribute values highlight', () {
    final spans =
        highlightCode('<a href="https://devly.app">Visit</a>', 'html', p, 12);
    expect(_plainText(spans), '<a href="https://devly.app">Visit</a>');
    expect(_colorOf(spans, '<a'), p.sky);
    expect(_colorOf(spans, 'href'), p.accent);
    expect(_colorOf(spans, '"https://devly.app"'), p.mint);
  });

  test('html: CSS property name before a colon highlights as accent', () {
    final spans = highlightCode('.highlight {\n  color: orange;\n}', 'html', p, 12);
    expect(_plainText(spans), '.highlight {\n  color: orange;\n}');
    expect(_colorOf(spans, 'color'), p.accent);
  });

  test('unknown track falls back to python highlighting without throwing', () {
    expect(() => highlightCode('print(1)', 'sql', p, 12), returnsNormally);
  });
}
