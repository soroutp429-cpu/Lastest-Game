import 'package:flutter/material.dart';

/// Arrow Flow's original brand palette. Names describe role, not a copied
/// source — every value here was chosen for this project.
abstract final class AppColors {
  // Brand
  static const Color violet = Color(0xFF6C4CF1);
  static const Color violetDeep = Color(0xFF4A2FD6);
  static const Color coral = Color(0xFFFF6F5E);
  static const Color mint = Color(0xFF2FE6B0);
  static const Color amber = Color(0xFFFFC24B);
  static const Color sky = Color(0xFF3FC1FF);

  // Light theme surfaces
  static const Color lightBg = Color(0xFFF6F5FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEFEBFB);

  // Dark theme surfaces
  static const Color darkBg = Color(0xFF120F1E);
  static const Color darkSurface = Color(0xFF1C1830);
  static const Color darkSurfaceAlt = Color(0xFF262045);

  static const List<Color> boardGradientLight = [Color(0xFFEFEBFB), Color(0xFFDCD3FA)];
  static const List<Color> boardGradientDark = [Color(0xFF241E3D), Color(0xFF181430)];

  static const List<Color> primaryButtonGradient = [violet, violetDeep];
  static const List<Color> successGradient = [mint, sky];
  static const List<Color> rewardGradient = [amber, coral];

  static const Color textLight = Color(0xFF201A38);
  static const Color textDark = Color(0xFFF1EEFB);
}
