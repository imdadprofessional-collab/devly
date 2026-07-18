import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/content_repository.dart';
import '../../state/progress_provider.dart';
import '../../theme/tokens.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = DevlyPalette.dark;
    final progress = ref.watch(progressProvider);
    final completedCount = progress.completedLessonIds.length;

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: p.accent,
                child: Text('MI',
                    style: TextStyle(
                        color: p.accentInk, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Imdadul',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: p.text)),
                  Text(
                      'Level ${1 + progress.xp ~/ 200} · ${trackDisplayName(progress.track)}',
                      style: TextStyle(fontSize: 12, color: p.textDim)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _StatCard(
                      p: p,
                      icon: Icons.local_fire_department,
                      color: p.coral,
                      value: '${progress.streakDays}',
                      label: 'day streak')),
              const SizedBox(width: 10),
              Expanded(
                  child: _StatCard(
                      p: p,
                      icon: Icons.star_rounded,
                      color: p.accent,
                      value: '${progress.xp}',
                      label: 'total XP')),
              const SizedBox(width: 10),
              Expanded(
                  child: _StatCard(
                      p: p,
                      icon: Icons.check_circle_rounded,
                      color: p.mint,
                      value: '$completedCount',
                      label: 'lessons done')),
            ],
          ),
          const SizedBox(height: 20),
          Text('BADGES',
              style: TextStyle(
                  fontFamily: monoFontFamily,
                  fontSize: 11,
                  letterSpacing: 1,
                  color: p.textDim)),
          const SizedBox(height: 8),
          Row(
            children: [
              _Badge(p: p, icon: Icons.emoji_events_rounded, color: p.accent),
              _Badge(p: p, icon: Icons.check_rounded, color: p.mint),
              _Badge(p: p, icon: Icons.auto_awesome, color: p.sky),
              _Badge(p: p, icon: Icons.lock_rounded, color: p.textDim, locked: true),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Icon(Icons.workspace_premium_rounded, color: p.accent),
              title: Text('Upgrade to Devly Pro',
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.text)),
              subtitle: Text('Unlimited AI help, advanced tracks, certificates',
                  style: TextStyle(fontSize: 12, color: p.textDim)),
              trailing: Icon(Icons.chevron_right_rounded, color: p.textDim),
              onTap: () => context.push('/paywall'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final DevlyPalette p;
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  const _StatCard(
      {required this.p,
      required this.icon,
      required this.color,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontFamily: monoFontFamily,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: p.text)),
            Text(label, style: TextStyle(fontSize: 10, color: p.textDim)),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final DevlyPalette p;
  final IconData icon;
  final Color color;
  final bool locked;
  const _Badge(
      {required this.p, required this.icon, required this.color, this.locked = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Opacity(
        opacity: locked ? 0.4 : 1,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}
