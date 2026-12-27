
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color darkNavy = Color(0xFF172033);

  // Backgrounds
  static const Color lightBackground = Color(0xFFF7F8FC);
  static const Color lightCardSurface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkCardSurface = Color(0xFF1E293B);

  // Functional colours
  static const Color successGreen = Color(0xFF10B981);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color rewardGold = Color(0xFFF59E0B);
  static const Color secondaryText = Color(0xFF64748B);
  static const Color darkSecondaryText = Color(0xFF94A3B8);
  static const Color accentPurple = Color(0xFF8B5CF6);

  static const Color lightBorder = Color(0xFFE8ECF4);
  static const Color darkBorder = Color(0xFF334155);

  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color warmOrange = Color(0xFFEA580C);
  static const Color warmIndigo = Color(0xFF4338CA);
  static const Color warmRose = Color(0xFFE11D48);

  // Expanded table colour palette.
  static const List<Color> table3DColors = [
    Color(0xFF7029D9),
    Color(0xFFF4510B),
    Color(0xFF009DB8),
    Color(0xFFE83E75),
    Color(0xFFF0A000),
    Color(0xFF00A77B),
    Color(0xFF1759DB),
    Color(0xFF8B5CF6),
    Color(0xFFDB2777),
    Color(0xFF0D9488),
    Color(0xFFEA580C),
    Color(0xFF4F46E5),
    Color(0xFF16A34A),
    Color(0xFF0284C7),
    Color(0xFFD946EF),
  ];

  static Color getTable3DColor(int index) {
    return table3DColors[index % table3DColors.length];
  }

  // Colour gradients used by number cards.
  static const List<List<Color>> home3DGradients = [
    [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
    [Color(0xFFF97316), Color(0xFFEA580C)],
    [Color(0xFF06B6D4), Color(0xFF0E7490)],
    [Color(0xFFEC4899), Color(0xFFBE185D)],
    [Color(0xFFF59E0B), Color(0xFFD97706)],
    [Color(0xFF10B981), Color(0xFF047857)],
    [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
    [Color(0xFFEF4444), Color(0xFFB91C1C)],
    [Color(0xFF14B8A6), Color(0xFF0F766E)],
    [Color(0xFFA855F7), Color(0xFF7E22CE)],
    [Color(0xFFE879F9), Color(0xFFA21CAF)],
    [Color(0xFF84CC16), Color(0xFF4D7C0F)],
    [Color(0xFF64748B), Color(0xFF334155)],
    [Color(0xFFFB7185), Color(0xFFE11D48)],
    [Color(0xFF38BDF8), Color(0xFF0369A1)],
  ];

  static List<Color> get3DGradient(int index) {
    return home3DGradients[index % home3DGradients.length];
  }

  static Color get3DColor(int index) {
    return getTable3DColor(index);
  }
}
