import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

/// Static paywall UI. Wiring "Start free trial" to a real purchase needs
/// RevenueCat + Play Billing (docs/03-tech-architecture.md §1) — until
/// those accounts exist, the CTA explains that instead of silently doing
/// nothing.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _yearly = true;

  static const _features = [
    'Unlimited AI code help',
    'Advanced & backend tracks',
    'Verified certificates',
    'No streak-freeze limits',
  ];

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.dark;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Devly Pro')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
            Icon(Icons.auto_awesome, size: 32, color: p.accent),
            const SizedBox(height: 8),
            Text('Unlock Devly Pro',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: p.text)),
            const SizedBox(height: 4),
            Text('Free stays free — Pro is for going further, faster.',
                style: TextStyle(fontSize: 13, color: p.textDim)),
            const SizedBox(height: 20),
            ...(_features.map((f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(Icons.check_rounded, color: p.mint, size: 18),
                      const SizedBox(width: 10),
                      Text(f, style: TextStyle(color: p.text, fontSize: 13.5)),
                    ],
                  ),
                ))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: p.surface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: _ToggleTab(label: 'Monthly', active: !_yearly, p: p, onTap: () => setState(() => _yearly = false))),
                  Expanded(child: _ToggleTab(label: 'Yearly · save 45%', active: _yearly, p: p, onTap: () => setState(() => _yearly = true))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Text(_yearly ? r'$4.99/mo, billed yearly' : r'$9.99/mo',
                        style: TextStyle(
                            fontFamily: monoFontFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: p.text)),
                    const SizedBox(height: 4),
                    Text('7-day free trial · cancel anytime',
                        style: TextStyle(fontSize: 11.5, color: p.textDim)),
                  ],
                ),
              ),
            ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Purchases need RevenueCat + Play Billing set up — see docs/03-tech-architecture.md.'),
                  ),
                );
              },
              child: const Text('Start free trial'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text('Maybe later', style: TextStyle(color: p.textDim)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool active;
  final DevlyPalette p;
  final VoidCallback onTap;
  const _ToggleTab({required this.label, required this.active, required this.p, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? p.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? p.text : p.textDim)),
      ),
    );
  }
}
