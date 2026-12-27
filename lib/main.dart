import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/state/session.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/splash_screen.dart';

void main() {
  runApp(
    ValueListenableBuilder<int>(
      valueListenable: Session.version,
      builder: (context, version, _) => ProviderScope(
        key: ValueKey(version),
        child: const GrowthXApp(),
      ),
    ),
  );
}

class GrowthXApp extends StatelessWidget {
  const GrowthXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrowthX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
