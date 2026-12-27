import 'math_skill_type.dart';

class SkillPerformance {
  final MathSkillType skill;
  final int totalAttempts;
  final int correctCount;
  final double totalTimeSeconds;
  final List<String> recentMistakes;

  const SkillPerformance({
    required this.skill,
    this.totalAttempts = 0,
    this.correctCount = 0,
    this.totalTimeSeconds = 0.0,
    this.recentMistakes = const [],
  });

  double get accuracyPercentage {
    if (totalAttempts == 0) return 0.0;
    return (correctCount / totalAttempts) * 100;
  }

  double get avgTimeSeconds {
    if (totalAttempts == 0) return 0.0;
    return totalTimeSeconds / totalAttempts;
  }

  double get masteryLevel {
    if (totalAttempts < 5) return 0.2;
    final accRatio = accuracyPercentage / 100;
    final speedBonus = avgTimeSeconds < 5.0 ? 0.1 : (avgTimeSeconds < 8.0 ? 0.05 : 0.0);
    return (accRatio + speedBonus).clamp(0.0, 1.0);
  }

  SkillPerformance copyWith({
    int? totalAttempts,
    int? correctCount,
    double? totalTimeSeconds,
    List<String>? recentMistakes,
  }) {
    return SkillPerformance(
      skill: skill,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      correctCount: correctCount ?? this.correctCount,
      totalTimeSeconds: totalTimeSeconds ?? this.totalTimeSeconds,
      recentMistakes: recentMistakes ?? this.recentMistakes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'skill': skill.name,
      'totalAttempts': totalAttempts,
      'correctCount': correctCount,
      'totalTimeSeconds': totalTimeSeconds,
      'recentMistakes': recentMistakes,
    };
  }

  factory SkillPerformance.fromJson(Map<String, dynamic> json) {
    final skillName = json['skill'] as String?;
    final skill = MathSkillType.values.firstWhere(
      (s) => s.name == skillName,
      orElse: () => MathSkillType.additionSubtraction,
    );

    return SkillPerformance(
      skill: skill,
      totalAttempts: json['totalAttempts'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      totalTimeSeconds: (json['totalTimeSeconds'] as num?)?.toDouble() ?? 0.0,
      recentMistakes: (json['recentMistakes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}
