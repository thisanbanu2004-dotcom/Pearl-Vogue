// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // ── Sign in with email / password ──────────────────────────
  Future<void> _login() async {
    final auth = context.read<AppAuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await auth.signIn(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Login failed'),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  // ── Google sign-in ─────────────────────────────────────────
  Future<void> _googleLogin() async {
    final auth = context.read<AppAuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await auth.signInWithGoogle();
    if (!mounted) return;
    if (ok) {
      navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Google sign-in failed'),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  // ── Forgot password ────────────────────────────────────────
  void _forgotPassword() {
    showDialog(
      context: context,
      builder: (ctx) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('Reset Password'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'Enter your email'),
            keyboardType: TextInputType.emailAddress,
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white),
              onPressed: () async {
                final authProvider = context.read<AppAuthProvider>();
                final messenger = ScaffoldMessenger.of(context);
                final sent = await authProvider.sendPasswordReset(ctrl.text);
                Navigator.pop(ctx);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(sent
                        ? 'Reset link sent! Check your email.'
                        : 'Failed to send reset link.'),
                  ),
                );
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          _buildWelcomePanel(),
          Expanded(child: _buildLoginForm(auth)),
        ],
      ),
    );
  }

  Widget _buildWelcomePanel() {
    return Container(
      width: 200,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.diamond_outlined, size: 48, color: Colors.white),
          SizedBox(height: 12),
          Text('Welcome!',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Find the design that suits you',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(AppAuthProvider auth) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Pearl Vogue',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            const Text('Sign in to your account',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
            const SizedBox(height: 28),

            // Email
            _buildLabel('Email'),
            const SizedBox(height: 6),
            _buildTextField(
                controller: _emailCtrl,
                hint: 'Enter your email...',
                icon: Icons.email_outlined),
            const SizedBox(height: 16),

            // Password
            _buildLabel('Password'),
            const SizedBox(height: 6),
            _buildPasswordField(),

            // Forgot password
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: _forgotPassword,
                  child: const Text('Forgot password',
                      style: TextStyle(
                          color: AppColors.primary, fontSize: 12))),
            ),
            const SizedBox(height: 8),

            // Login button
            auth.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary))
                : ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('Login',
                        style: TextStyle(fontSize: 16))),

            const SizedBox(height: 16),
            const Center(
                child: Text('or continue with',
                    style: TextStyle(
                        color: AppColors.textGrey, fontSize: 12))),
            const SizedBox(height: 12),

            // Google button
            OutlinedButton.icon(
              onPressed: auth.isLoading ? null : _googleLogin,
              icon: const Icon(Icons.g_mobiledata,
                  color: Colors.red, size: 28),
              label: const Text('Sign in with Google',
                  style: TextStyle(color: AppColors.textDark)),
              style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  side: const BorderSide(color: AppColors.primary)),
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? ",
                    style: TextStyle(
                        color: AppColors.textGrey, fontSize: 13)),
                GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RegisterScreen())),
                  child: const Text('Register',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text,
      style: const TextStyle(
          fontWeight: FontWeight.w600, color: AppColors.textDark));

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
              const TextStyle(color: AppColors.textGrey, fontSize: 13),
          prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: TextField(
        controller: _passwordCtrl,
        obscureText: _obscure,
        decoration: InputDecoration(
          hintText: 'Enter your password',
          hintStyle:
              const TextStyle(color: AppColors.textGrey, fontSize: 13),
          prefixIcon: const Icon(Icons.lock_outline,
              color: AppColors.primary, size: 20),
          suffixIcon: IconButton(
            icon: Icon(
                _obscure ? Icons.visibility_off : Icons.visibility,
                color: AppColors.textGrey,
                size: 20),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
