import 'package:flutter/material.dart';

class AppColors {
  static const Color darkBgTop = Color(0xFF072a58);
  static const Color darkBgBottom = Color(0xFF1B2631);
  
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
    fontSize: 42, 
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.2,
  );
  
  static const TextStyle brandLogoHighlight = TextStyle(
    color: Color(0xFF64FFDA), // Minty Cyan
  );
}