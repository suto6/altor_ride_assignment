import 'package:flutter/material.dart';

import '../app_theme.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.mainGradient, // Using your blue-cyan gradient
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo from your image
            const Icon(
              Icons.directions_run_rounded,
              size: 100,
              color: AppColors.accentColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'ActiveLife',
              style: AppTextStyles.brandLogo,
            ),
            const Text(
              'Your Journey, Refined.',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            
            const SizedBox(height: 80),

            // Unified Google Sign-In Button
            GestureDetector(
              onTap: () {
                // TODO: Trigger Google Auth Logic
                print("Google Sign In Triggered");
              },
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyanAccent.withOpacity(0.5),
                      blurRadius: 15,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Image.network(
                    //   'https://tinyurl.com/google-logo-png', // Google Icon
                    //   height: 24,
                    // ),
                    // const SizedBox(width: 12),
                    const Text(
                      'Sign in with Google',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            // The decorative swirl icon from your image
            // Opacity(
            //   opacity: 0.5,
            //   child: Icon(Icons.waves_rounded, size: 100, color: Colors.white),
            // ),
          ],
        ),
      ),
    );
  }
}