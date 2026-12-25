import 'package:flutter/material.dart';

class MathLesson {
  final String id;
  final String title;
  final String content;
  final String formula;
  final List<String> examples;

  const MathLesson({
    required this.id,
    required this.title,
    required this.content,
    required this.formula,
    required this.examples,
  });
}

class MathTopic {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color accentColor;
  final int totalLessons;
  final int completedLessons;
  final List<MathLesson> lessons;
  final List<String> concepts;

  const MathTopic({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.totalLessons,
    this.completedLessons = 0,
    this.lessons = const [],
    this.concepts = const [],
  });

  double get progress => totalLessons == 0 ? 0 : completedLessons / totalLessons;
}
