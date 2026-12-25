import 'package:flutter/material.dart';

class MathGameItem {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String defaultTopic;
  final String difficulty;

  const MathGameItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.defaultTopic,
    this.difficulty = 'Medium',
  });
}

class MathGamesData {
  MathGamesData._();

  static final List<MathGameItem> games = [
    const MathGameItem(
      id: 'game_add',
      title: 'Addition Challenge',
      description: 'Rapid-fire addition equations. Train speed and accuracy.',
      icon: Icons.add_circle_outline,
      color: Color(0xFF2563EB),
      defaultTopic: 'Addition',
    ),
    const MathGameItem(
      id: 'game_sub',
      title: 'Subtraction Challenge',
      description: 'Test your mental subtraction skills under pressure.',
      icon: Icons.remove_circle_outline,
      color: Color(0xFFDC2626),
      defaultTopic: 'Subtraction',
    ),
    const MathGameItem(
      id: 'game_mul',
      title: 'Multiplication Rush',
      description: 'Lightning-fast multiplication tables and products.',
      icon: Icons.close_rounded,
      color: Color(0xFF9333EA),
      defaultTopic: 'Multiplication',
    ),
    const MathGameItem(
      id: 'game_div',
      title: 'Division Challenge',
      description: 'Master fast mental division and quick quotients.',
      icon: Icons.percent,
      color: Color(0xFFEA580C),
      defaultTopic: 'Division',
    ),
    const MathGameItem(
      id: 'game_pct',
      title: 'Percentage Master',
      description: 'Calculate percentages, discounts, and fractions on the fly.',
      icon: Icons.pie_chart_outline,
      color: Color(0xFF0284C7),
      defaultTopic: 'Percentage',
    ),
    const MathGameItem(
      id: 'game_missing',
      title: 'Missing Number',
      description: 'Find the missing term in math equations quickly.',
      icon: Icons.help_outline_rounded,
      color: Color(0xFF059669),
      defaultTopic: 'Missing Number',
    ),
    const MathGameItem(
      id: 'game_tf',
      title: 'True or False',
      description: 'Is the equation correct? Decide in split seconds!',
      icon: Icons.rule_rounded,
      color: Color(0xFFD97706),
      defaultTopic: 'True/False',
    ),
    const MathGameItem(
      id: 'game_sq',
      title: 'Number Puzzle',
      description: 'Squaring, roots, and number pattern recognition.',
      icon: Icons.extension_outlined,
      color: Color(0xFF7C3AED),
      defaultTopic: 'Squares',
    ),
    const MathGameItem(
      id: 'game_speed',
      title: 'Speed Rush (60s)',
      description: '60 seconds of maximum speed mixed mental arithmetic.',
      icon: Icons.timer_rounded,
      color: Color(0xFFF59E0B),
      defaultTopic: 'Mental Maths',
    ),
    const MathGameItem(
      id: 'game_mixed',
      title: 'Mixed Maths Challenge',
      description: 'Random questions across all topics for all-round mastery.',
      icon: Icons.auto_awesome,
      color: Color(0xFF16A34A),
      defaultTopic: 'Mental Maths',
    ),
  ];
}
