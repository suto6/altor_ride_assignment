import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utilis/app_theme.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Using MediaQuery ensures the button never overflows on small screens
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_run_rounded, size: 100, color: Colors.white),
            const SizedBox(height: 16),
            const Text('ActiveLife', style: AppTextStyles.brandLogo),
            const Text('Your Journey, Refined.', style: TextStyle(color: Colors.white70)),
            
            const SizedBox(height: 80),

            // Corrected Google Sign-In Button
            GestureDetector(
              onTap: () => print("Trigger Google Auth Logic"),
              child: Container(
                width: screenWidth * 0.85, // Dynamic width prevents overflow
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyanAccent.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Using a local Icon instead of a 404 URL prevents errors
                    // Icon(Icons.g_mobiledata, color: Colors.black, size: 30),
                    // SizedBox(width: 8),
                    Text(
                      'Sign in with Google',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 60),
            // Decorative Waves
            const Opacity(
              opacity: 0.3,
              child: Icon(Icons.waves_rounded, size: 80, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}