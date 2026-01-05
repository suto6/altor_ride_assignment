import 'package:flutter/material.dart';

class AppColors {
  // Deep Navy/Charcoal Palette from your image
  static const Color darkBgTop = Color(0xFF072a58);
  static const Color darkBgBottom = Color(0xFF1B2631);
  
  // The vibrant Neon Cyan for the button border and highlights
  static const Color neonCyan = Color(0xFF00FFFF); 
  static const Color accentColor = Colors.white;

  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [darkBgTop, darkBgBottom],
  );
}

class AppTextStyles {
  static const TextStyle brandLogo = TextStyle(
    fontSize: 42, // Increased size to match your image
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.2,
  );
  
  // "Life" part of ActiveLife has a different color in the image
  static const TextStyle brandLogoHighlight = TextStyle(
    color: Color(0xFF64FFDA), // Minty Cyan
  );
}