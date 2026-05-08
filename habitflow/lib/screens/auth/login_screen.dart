import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_overlay.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() { _emailController.dispose(); _passwordController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: LoadingOverlay(
        isLoading: auth.isLoading,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                // Logo
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]), borderRadius: BorderRadius.circular(18)),
                  child: const Icon(Icons.track_changes_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 24),
                Text('Welcome back', style: theme.textTheme.displaySmall),
                const SizedBox(height: 8),
                Text('Sign in to continue building habits', style: theme.textTheme.bodyLarge?.copyWith(color: theme.textTheme.bodySmall?.color)),
                const SizedBox(height: 36),
                // Error
                if (auth.error != null) Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [const Icon(Icons.error_outline, color: AppColors.error, size: 20), const SizedBox(width: 8), Expanded(child: Text(auth.error!, style: const TextStyle(color: AppColors.error, fontSize: 13)))]),
                ),
                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                        validator: (v) { if (v == null || v.isEmpty) return 'Email is required'; return null; },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscurePassword = !_obscurePassword)),
                        ),
                        validator: (v) { if (v == null || v.isEmpty) return 'Password is required'; return null; },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _signIn, child: const Text('Sign In'))),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Divider
                Row(children: [Expanded(child: Divider(color: theme.dividerColor)), Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('or', style: theme.textTheme.bodySmall)), Expanded(child: Divider(color: theme.dividerColor))]),
                const SizedBox(height: 20),
                // Google Sign In
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _signInWithGoogle,
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                    label: const Text('Continue with Google'),
                  ),
                ),
                const SizedBox(height: 24),
                // Sign up link
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
                    child: RichText(
                      text: TextSpan(style: theme.textTheme.bodyMedium, children: [
                        const TextSpan(text: "Don't have an account? "),
                        TextSpan(text: 'Sign Up', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Guest mode
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    child: const Text('Continue as Guest (Test Mode)', style: TextStyle(color: Colors.grey)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await context.read<AuthProvider>().signInWithEmail(_emailController.text.trim(), _passwordController.text);
    if (success && mounted) {
      final auth = context.read<AuthProvider>();
      if (auth.isOnboardingComplete) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(context, '/initial-habits');
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    final success = await context.read<AuthProvider>().signInWithGoogle();
    if (success && mounted) {
      final auth = context.read<AuthProvider>();
      if (auth.isOnboardingComplete) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(context, '/initial-habits');
      }
    }
  }
}
