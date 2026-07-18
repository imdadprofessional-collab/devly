import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../state/progress_provider.dart';
import '../../theme/tokens.dart';

class CertificateScreen extends ConsumerWidget {
  final String lessonId;
  const CertificateScreen({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = DevlyPalette.dark;
    final unitAsync = ref.watch(pythonUnit1Provider);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: unitAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('$e')),
          data: (unit) {
            final lesson = unit.lessons.firstWhere((l) => l.lessonId == lessonId);
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                  Text('Project complete!',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700, color: p.text)),
                  Text('${lesson.projectTitle} · ${unit.title}',
                      style: TextStyle(fontSize: 12.5, color: p.textDim)),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                    decoration: BoxDecoration(
                      border: Border.all(color: p.accent, width: 1.5),
                      borderRadius: BorderRadius.circular(DevlyRadius.lg),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [p.accent.withValues(alpha: 0.12), p.surface],
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.emoji_events_rounded, size: 40, color: p.accent),
                        const SizedBox(height: 10),
                        Text('DEVLY · CERTIFICATE OF COMPLETION',
                            style: TextStyle(
                                fontFamily: monoFontFamily,
                                fontSize: 10.5,
                                letterSpacing: 1,
                                color: p.textDim)),
                        const SizedBox(height: 6),
                        Text(lesson.projectTitle ?? '',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700, color: p.text)),
                        const SizedBox(height: 4),
                        Text('Awarded to Imdadul',
                            style: TextStyle(fontSize: 12, color: p.textDim)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          alignment: WrapAlignment.center,
                          children: const [
                            _Tag('Python'),
                            _Tag('Loops'),
                            _Tag('Functions'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Add it to your portfolio, or share it straight to LinkedIn.',
                    style: TextStyle(fontSize: 12.5, color: p.textDim),
                  ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Share sheet wiring is a later milestone.')),
                    ),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: const Text('Share certificate'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Back to path'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.border),
      ),
      child: Text(label,
          style: TextStyle(fontFamily: monoFontFamily, fontSize: 10, color: p.textDim)),
    );
  }
}
