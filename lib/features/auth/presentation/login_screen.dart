import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_shell.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_background.dart';
import 'auth_provider.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  /// Opens the demo right away, for links that end in ?demo=1.
  final bool startDemo;

  const LoginScreen({super.key, this.startDemo = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _openingDemo = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.startDemo) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startDemo());
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    await _enterApp(
      () => ref.read(authProvider.notifier).login(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          ),
    );
  }

  Future<void> _startDemo() async {
    setState(() => _openingDemo = true);
    await _enterApp(() => ref.read(authProvider.notifier).startDemo());
    if (mounted) setState(() => _openingDemo = false);
  }

  /// Runs a sign-in and opens the app only if it worked.
  Future<void> _enterApp(Future<void> Function() signIn) async {
    try {
      await signIn();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AppShell()),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  void _goToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState is AsyncLoading;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),

                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: AppColors.vividGradient(AppColors.primary),
                      shape: BoxShape.circle,
                      boxShadow: AppColors.glow(AppColors.primary, opacity: 0.4, blur: 30),
                    ),
                    child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 38),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                const Text(
                  'Welcome back',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.displayLarge,
                ),

                const SizedBox(height: AppSpacing.xs),

                const Text(
                  'Log in to continue building your streak',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMuted,
                ),

                const SizedBox(height: AppSpacing.xl),

                OutlinedButton.icon(
                  onPressed: isLoading ? null : _startDemo,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    _openingDemo ? 'Opening the demo...' : 'Try the demo, no sign-up',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                if (_openingDemo) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'The free server may need up to a minute to wake up.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted,
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter your email';
                    if (!value.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),

                const SizedBox(height: AppSpacing.md),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter your password';
                    if (value.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),

                const SizedBox(height: AppSpacing.xl),

                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isLoading
                        ? null
                        : AppColors.glow(AppColors.primary, opacity: 0.35, blur: 20),
                  ),
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _login,
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Log in'),
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?", style: AppTextStyles.bodyMuted),
                    TextButton(
                      onPressed: isLoading ? null : _goToRegister,
                      child: const Text('Sign up'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
