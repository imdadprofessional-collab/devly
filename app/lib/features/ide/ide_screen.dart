import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/execution/execution_result.dart';
import '../../state/execution_provider.dart';
import '../../state/progress_provider.dart';
import '../../theme/code_highlighter.dart';
import '../../theme/tokens.dart';

const _starterCodeForTrack = {
  'python': 'def total(cart):\n'
      '    return sum(cart)\n'
      '\n'
      'cart = [4.5, 2.0, "3"]\n'
      'print(total(cart))',
  'javascript': 'function total(cart) {\n'
      '  return cart.reduce((a, b) => a + b);\n'
      '}\n'
      '\n'
      'const cart = [4.5, 2.0, "3"];\n'
      'console.log(total(cart));',
};

const _fileNameForTrack = {
  'python': 'app.py',
  'javascript': 'app.js',
  'html': 'index.html',
};

/// A real, editable playground: type code, hit Run, get real stdout/stderr
/// back from a Piston-compatible execution service (see
/// docs/03-tech-architecture.md "Code execution sandbox" for why this must
/// go through a real sandboxing service rather than anything hand-rolled).
/// Falls back to an honest "not configured" explainer — never fabricated
/// output — when no service is deployed yet, which is the default today.
class IdeScreen extends ConsumerStatefulWidget {
  const IdeScreen({super.key});

  @override
  ConsumerState<IdeScreen> createState() => _IdeScreenState();
}

class _IdeScreenState extends ConsumerState<IdeScreen> {
  late String _track;
  late _HighlightingController _controller;
  ExecutionResult? _result;
  String? _error;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _track = ref.read(progressProvider).track ?? 'python';
    _controller = _HighlightingController(
      track: _track,
      palette: DevlyPalette.dark,
      text: _starterCodeForTrack[_track] ?? _starterCodeForTrack['python']!,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final repo = ref.read(executionRepositoryProvider);
    setState(() {
      _running = true;
      _result = null;
      _error = null;
    });
    try {
      final result = await repo.run(track: _track, code: _controller.text);
      setState(() => _result = result);
    } on ExecutionServiceException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.dark;
    final canRun = _track != 'html';
    final fileName = _fileNameForTrack[_track] ?? 'app.py';

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Playground')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [_FileTab(label: fileName, active: true, p: p)]),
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
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    style: TextStyle(
                        fontFamily: monoFontFamily, fontSize: 13, color: p.text),
                    cursorColor: p.accent,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
            ),
            if (_running) ...[
              const SizedBox(height: 10),
              Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: p.mint,
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              _OutputBox(text: _error!, color: p.textDim, p: p),
            ],
            if (_result != null) ...[
              const SizedBox(height: 10),
              _OutputBox(
                text: _result!.hasError
                    ? (_result!.stderr.isEmpty ? '(exited ${_result!.exitCode})' : _result!.stderr)
                    : (_result!.stdout.isEmpty ? '(no output)' : _result!.stdout),
                color: _result!.hasError ? p.coral : const Color(0xFF7EE6C4),
                p: p,
              ),
              const SizedBox(height: 10),
              _AskAiStub(p: p),
            ],
            const SizedBox(height: 12),
            Tooltip(
              message: canRun
                  ? ''
                  : 'HTML/CSS has no interpreter to run — it renders in a browser instead.',
              child: ElevatedButton.icon(
                onPressed: canRun && !_running ? _run : null,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Run'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.mint,
                  foregroundColor: p.mintInk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutputBox extends StatelessWidget {
  final String text;
  final Color color;
  final DevlyPalette p;
  const _OutputBox({required this.text, required this.color, required this.p});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF05070C),
        borderRadius: BorderRadius.circular(DevlyRadius.sm),
      ),
      child: Text(
        text,
        style: TextStyle(fontFamily: monoFontFamily, color: color, fontSize: 12),
      ),
    );
  }
}

class _AskAiStub extends StatelessWidget {
  final DevlyPalette p;
  const _AskAiStub({required this.p});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: Text(
              'Ask AI needs the askAiTutor Cloud Function deployed — see '
              'functions/README.md.',
              style: TextStyle(fontSize: 12, color: p.textDim, height: 1.4),
            ),
          ),
        ],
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

/// A [TextEditingController] that renders its own text through
/// [highlightCode] instead of a single flat style — the editable
/// equivalent of the read-only RichText highlighting used elsewhere
/// (lesson_screen.dart), so the playground doesn't regress to plain text
/// just because it became editable.
class _HighlightingController extends TextEditingController {
  _HighlightingController({
    required this.track,
    required this.palette,
    required String text,
  }) : super(text: text);

  final String track;
  final DevlyPalette palette;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    return TextSpan(children: highlightCode(text, track, palette, 13));
  }
}
