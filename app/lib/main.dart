import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';

void main() {
  runApp(const ProviderScope(child: DevlyApp()));
}

class DevlyApp extends StatelessWidget {
  const DevlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Devly',
      debugShowCheckedModeBanner: false,
      theme: buildDevlyTheme(DevlyPalette.dark, Brightness.dark),
      routerConfig: appRouter,
    );
  }
}
