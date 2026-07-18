import 'package:flutter/material.dart';
import '../../theme/code_highlighter.dart';
import '../../theme/tokens.dart';

/// A playground mock. The editor/output shown here is fixed demo content —
/// wiring "Run" to a real interpreter needs the sandboxed execution service
/// described in docs/03-tech-architecture.md §1 (never execute arbitrary
/// user code unsandboxed). "Ask AI" needs the AI proxy from the same doc.
class IdeScreen extends StatefulWidget {
  const IdeScreen({super.key});

  @override
  State<IdeScreen> createState() => _IdeScreenState();
}

class _IdeScreenState extends State<IdeScreen> {
  bool _ran = false;

  static const _code = 'def total(cart):\n'
      '    return sum(cart)\n'
      '\n'
      'cart = [4.5, 2.0, "3"]\n'
      'print(total(cart))';

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.dark;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Playground')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _FileTab(label: 'app.py', active: true, p: p),
                _FileTab(label: 'utils.py', active: false, p: p),
              ],
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border.all(color: p.border),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(DevlyRadius.md),
                    bottomLeft: Radius.circular(DevlyRadius.md),
                    bottomRight: Radius.circular(DevlyRadius.md),
                  ),
                ),
                child: SingleChildScrollView(
                  child: RichText(
                    text: TextSpan(
                      children: highlightPython(_code, p, 13),
                    ),
                  ),
                ),
              ),
            ),
            if (_ran) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF05070C),
                  borderRadius: BorderRadius.circular(DevlyRadius.sm),
                ),
                child: Text(
                  'TypeError: unsupported operand type(s) for +: \'float\' and \'str\'',
                  style: TextStyle(
                      fontFamily: monoFontFamily, color: p.coral, fontSize: 12),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.sky.withValues(alpha: 0.12),
                  border: Border.all(color: p.sky.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(DevlyRadius.md),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome, size: 16, color: p.sky),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                              fontSize: 12, color: p.text, height: 1.4),
                          children: [
                            const TextSpan(
                                text: 'Ask AI: ',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                            TextSpan(
                              text: 'item 3 in cart is a string, not a '
                                  'number — sum() can\'t add text to numbers.',
                              style: TextStyle(color: p.textDim),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => setState(() => _ran = true),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Run'),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.mint,
                foregroundColor: p.mintInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileTab extends StatelessWidget {
  final String label;
  final bool active;
  final DevlyPalette p;
  const _FileTab({required this.label, required this.active, required this.p});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        color: active ? p.surface : p.surface2,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        border: active
            ? Border(top: BorderSide(color: p.accent, width: 2))
            : null,
      ),
      child: Text(label,
          style: TextStyle(
              fontFamily: monoFontFamily,
              fontSize: 11,
              color: active ? p.text : p.textDim)),
    );
  }
}
