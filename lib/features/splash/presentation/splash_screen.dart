import 'package:flutter/material.dart';

import '../../../core/router/app_shell.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_background.dart';
import '../../auth/presentation/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Used once, so logging out of the demo does not start it again.
  static bool _demoLinkUsed = false;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    final token = await TokenStorage.getToken();

    if (!mounted) return;

    if (token == null || token.isEmpty) {
      final startDemo =
          !_demoLinkUsed && Uri.base.queryParameters['demo'] == '1';
      _demoLinkUsed = true;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen(startDemo: startDemo)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AppShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: AppColors.vividGradient(AppColors.primary),
              shape: BoxShape.circle,
              boxShadow: AppColors.glow(AppColors.primary, opacity: 0.45, blur: 36),
            ),
            child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 44),
          ),
        ),
      ),
    );
  }
}
