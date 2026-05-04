import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette._();

  static const Color navy = Color(0xFF0A1B45);
  static const Color deepBlue = Color(0xFF0A2A6B);
  static const Color surface = Color(0xFFF4F7FB);
  static const Color card = Colors.white;
  static const Color text = Color(0xFF121C2E);
  static const Color mutedText = Color(0xFF6F7B92);
  static const Color mint = Color(0xFF20D3A3);
  static const Color green = Color(0xFF37C66B);
  static const Color danger = Color(0xFFE15461);
  static const Color accentBlue = Color(0xFF2F71F0);

  static const LinearGradient appGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0B1D4D), Color(0xFF0A255D), Color(0xFF0A314F)],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF25C7C8), Color(0xFF3FCB56)],
  );
}

