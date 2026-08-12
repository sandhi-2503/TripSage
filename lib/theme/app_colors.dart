import 'package:flutter/material.dart';

class AppColors {
  // ==========================================================
  // Background Colors
  // ==========================================================

  static const Color background = Color(0xFF07111F);
  static const Color scaffold = Color(0xFF08111E);
  static const Color sidebar = Color(0xFF0B1525);

  static const Color card = Color(0xFF162235);

  static const Color surface = Color(0xFF111C2D);
  static const Color surfaceLight = Color(0xFF1A2638);

  // ==========================================================
  // Primary Colors
  // ==========================================================

  static const Color primary = Color(0xFF00D4FF);
  static const Color secondary = Color(0xFF00E5B0);

  static const Color teal = Color(0xFF00C2A8);

  // ==========================================================
  // Status Colors
  // ==========================================================

  static const Color green = Color(0xFF22C55E);
  static const Color safeGreen = Color(0xFF1ED760);

  static const Color red = Color(0xFFEF4444);

  static const Color blue = Color(0xFF3B82F6);
  static const Color purple = Color(0xFFA855F7);
  static const Color orange = Color(0xFFFF8A00);
  static const Color cyan = Color(0xFF00BCD4);

  // ==========================================================
  // Text Colors
  // ==========================================================

  static const Color white = Colors.white;

  static const Color textPrimary = Colors.white;

  static const Color textSecondary = Color(0xFF9CA3AF);

  static const Color hint = Color(0xFF6B7280);

  // ==========================================================
  // Borders
  // ==========================================================

  static const Color border = Color(0xFF223248);

  static const Color divider = Color(0xFF27384C);

  // ==========================================================
  // Emergency Colors
  // ==========================================================

  static const Color emergencyRed = Color(0xFFFF365D);

  static const Color emergencyDark = Color(0xFF62152A);

  static const Color emergencyLight = Color(0xFFFF5B78);

  // ==========================================================
  // Card Colors
  // ==========================================================

  static const Color greenCard = Color(0xFF1ECF75);

  static const Color redCard = Color(0xFFFF4D67);

  static const Color blueCard = Color(0xFF4A6CFF);

  static const Color orangeCard = Color(0xFFFFB11A);

  static const Color purpleCard = Color(0xFF9B4DFF);

  static const Color tealCard = Color(0xFF00BCD4);

  // ==========================================================
  // Gradients
  // ==========================================================

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF07111F),
      Color(0xFF0A1628),
      Color(0xFF0C1C31),
    ],
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF521224),
      Color(0xFF731B33),
      Color(0xFF942543),
    ],
  );

  static const LinearGradient sosGradient = LinearGradient(
    colors: [
      Color(0xFFFF3358),
      Color(0xFFFF1744),
    ],
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [
      Color(0xFF22C55E),
      Color(0xFF16A34A),
    ],
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [
      Color(0xFF3B82F6),
      Color(0xFF2563EB),
    ],
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [
      Color(0xFFA855F7),
      Color(0xFF9333EA),
    ],
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [
      Color(0xFFFF9800),
      Color(0xFFF57C00),
    ],
  );

  static const LinearGradient tealGradient = LinearGradient(
    colors: [
      Color(0xFF00BCD4),
      Color(0xFF0097A7),
    ],
  );

  // ==========================================================
  // Shadows
  // ==========================================================

  static final List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.30),
      blurRadius: 15,
      spreadRadius: 1,
      offset: const Offset(0, 8),
    ),
  ];

  static final List<BoxShadow> glowRed = [
    BoxShadow(
      color: emergencyRed.withValues(alpha: 0.55),
      blurRadius: 25,
      spreadRadius: 2,
    ),
  ];

  static final List<BoxShadow> glowBlue = [
    BoxShadow(
      color: primary.withValues(alpha: 0.45),
      blurRadius: 18,
      spreadRadius: 2,
    ),
  ];

  static final List<BoxShadow> glowGreen = [
    BoxShadow(
      color: safeGreen.withValues(alpha: 0.45),
      blurRadius: 18,
      spreadRadius: 2,
    ),
  ];
}