import 'package:flutter/material.dart';

enum LearningStatus {
  notStarted,
  learning,
  practising,
  confident,
  reviewDue,
}

extension LearningStatusX on LearningStatus {
  String get displayName {
    switch (this) {
      case LearningStatus.notStarted:
        return 'Not Started';
      case LearningStatus.learning:
        return 'Learning';
      case LearningStatus.practising:
        return 'Practising';
      case LearningStatus.confident:
        return 'Confident';
      case LearningStatus.reviewDue:
        return 'Review Due';
    }
  }

  Color get color {
    switch (this) {
      case LearningStatus.notStarted:
        return const Color(0xFF94A3B8);
      case LearningStatus.learning:
        return const Color(0xFFF59E0B);
      case LearningStatus.practising:
        return const Color(0xFF3B82F6);
      case LearningStatus.confident:
        return const Color(0xFF10B981);
      case LearningStatus.reviewDue:
        return const Color(0xFFEF4444);
    }
  }

  IconData get icon {
    switch (this) {
      case LearningStatus.notStarted:
        return Icons.circle_outlined;
      case LearningStatus.learning:
        return Icons.menu_book_rounded;
      case LearningStatus.practising:
        return Icons.fitness_center_rounded;
      case LearningStatus.confident:
        return Icons.verified_rounded;
      case LearningStatus.reviewDue:
        return Icons.alarm_rounded;
    }
  }
}

class TrickProgress {
  final String trickId;
  final int attempts;
  final int correctAnswers;
  final int totalQuestionsAnswered;
  final double accuracyPercentage;
  final DateTime? lastPracticeDate;
  final DateTime? nextReviewDate;
  final LearningStatus status;

  const TrickProgress({
    required this.trickId,
    this.attempts = 0,
    this.correctAnswers = 0,
    this.totalQuestionsAnswered = 0,
    this.accuracyPercentage = 0.0,
    this.lastPracticeDate,
    this.nextReviewDate,
    this.status = LearningStatus.notStarted,
  });

  bool get isReviewDue {
    if (nextReviewDate == null) return false;
    return DateTime.now().isAfter(nextReviewDate!);
  }

  LearningStatus get computedStatus {
    if (attempts == 0 || totalQuestionsAnswered == 0) {
      return LearningStatus.notStarted;
    }
    if (isReviewDue) {
      return LearningStatus.reviewDue;
    }
    if (accuracyPercentage >= 85.0 && attempts >= 2) {
      return LearningStatus.confident;
    }
    if (accuracyPercentage >= 60.0) {
      return LearningStatus.practising;
    }
    return LearningStatus.learning;
  }

  TrickProgress copyWith({
    String? trickId,
    int? attempts,
    int? correctAnswers,
    int? totalQuestionsAnswered,
    double? accuracyPercentage,
    DateTime? lastPracticeDate,
    DateTime? nextReviewDate,
    LearningStatus? status,
  }) {
    return TrickProgress(
      trickId: trickId ?? this.trickId,
      attempts: attempts ?? this.attempts,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalQuestionsAnswered: totalQuestionsAnswered ?? this.totalQuestionsAnswered,
      accuracyPercentage: accuracyPercentage ?? this.accuracyPercentage,
      lastPracticeDate: lastPracticeDate ?? this.lastPracticeDate,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trickId': trickId,
      'attempts': attempts,
      'correctAnswers': correctAnswers,
      'totalQuestionsAnswered': totalQuestionsAnswered,
      'accuracyPercentage': accuracyPercentage,
      'lastPracticeDate': lastPracticeDate?.toIso8601String(),
      'nextReviewDate': nextReviewDate?.toIso8601String(),
      'status': status.name,
    };
  }

  factory TrickProgress.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String? ?? 'notStarted';
    final status = LearningStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => LearningStatus.notStarted,
    );

    return TrickProgress(
      trickId: json['trickId'] as String,
      attempts: (json['attempts'] as num? ?? 0).toInt(),
      correctAnswers: (json['correctAnswers'] as num? ?? 0).toInt(),
      totalQuestionsAnswered: (json['totalQuestionsAnswered'] as num? ?? 0).toInt(),
      accuracyPercentage: (json['accuracyPercentage'] as num? ?? 0.0).toDouble(),
      lastPracticeDate: json['lastPracticeDate'] != null ? DateTime.tryParse(json['lastPracticeDate'] as String) : null,
      nextReviewDate: json['nextReviewDate'] != null ? DateTime.tryParse(json['nextReviewDate'] as String) : null,
      status: status,
    );
  }
}
