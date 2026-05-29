import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import 'login_screen.dart';
import 'home_screen.dart';

/// Listens to Firebase auth state and routes accordingly.
/// Shown briefly on app start with a logo animation.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Waiting for Firebase to respond
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildSplash();
        }
        // User is signed in → go to Home
        if (snapshot.hasData && snapshot.data != null) {
          return const HomeScreen();
        }
        // Not signed in → go to Login
        return const LoginScreen();
      },
    );
  }

  Widget _buildSplash() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.diamond_outlined,
                  size: 50, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pearl Vogue',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Find the design that suits you',
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
