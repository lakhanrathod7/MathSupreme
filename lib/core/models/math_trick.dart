import 'package:flutter/material.dart';

enum TrickCollection {
  mentalMaths,
  vedicMaths,
  trachtenberg,
}

extension TrickCollectionX on TrickCollection {
  String get displayName {
    switch (this) {
      case TrickCollection.mentalMaths:
        return 'Mental Maths';
      case TrickCollection.vedicMaths:
        return 'Vedic Mathematics';
      case TrickCollection.trachtenberg:
        return 'Trachtenberg System';
    }
  }

  String get shortNote {
    switch (this) {
      case TrickCollection.mentalMaths:
        return 'Modern mental calculation techniques';
      case TrickCollection.vedicMaths:
        return 'System derived by Bharati Krishna Tirthaji (1911–1918)';
      case TrickCollection.trachtenberg:
        return 'System developed by Jakow Trachtenberg in 1944';
    }
  }
}

enum TrickOperationCategory {
  addition,
  subtraction,
  multiplication,
  division,
  percentages,
  special,
}

extension TrickOperationCategoryX on TrickOperationCategory {
  String get displayName {
    switch (this) {
      case TrickOperationCategory.addition:
        return 'Addition';
      case TrickOperationCategory.subtraction:
        return 'Subtraction';
      case TrickOperationCategory.multiplication:
        return 'Multiplication';
      case TrickOperationCategory.division:
        return 'Division';
      case TrickOperationCategory.percentages:
        return 'Percentages';
      case TrickOperationCategory.special:
        return 'Special Rules';
    }
  }

  IconData get icon {
    switch (this) {
      case TrickOperationCategory.addition:
        return Icons.add_circle_outline_rounded;
      case TrickOperationCategory.subtraction:
        return Icons.remove_circle_outline_rounded;
      case TrickOperationCategory.multiplication:
        return Icons.close_rounded;
      case TrickOperationCategory.division:
        return Icons.safety_divider_rounded;
      case TrickOperationCategory.percentages:
        return Icons.percent_rounded;
      case TrickOperationCategory.special:
        return Icons.auto_awesome_rounded;
    }
  }

  Color get color {
    switch (this) {
      case TrickOperationCategory.addition:
        return const Color(0xFF2563EB);
      case TrickOperationCategory.subtraction:
        return const Color(0xFFE11D48);
      case TrickOperationCategory.multiplication:
        return const Color(0xFF8B5CF6);
      case TrickOperationCategory.division:
        return const Color(0xFFEA580C);
      case TrickOperationCategory.percentages:
        return const Color(0xFF059669);
      case TrickOperationCategory.special:
        return const Color(0xFFD97706);
    }
  }
}

enum TrickDifficulty {
  beginner,
  intermediate,
  advanced,
}

extension TrickDifficultyX on TrickDifficulty {
  String get displayName {
    switch (this) {
      case TrickDifficulty.beginner:
        return 'Beginner';
      case TrickDifficulty.intermediate:
        return 'Intermediate';
      case TrickDifficulty.advanced:
        return 'Advanced';
    }
  }

  Color get color {
    switch (this) {
      case TrickDifficulty.beginner:
        return const Color(0xFF10B981);
      case TrickDifficulty.intermediate:
        return const Color(0xFF3B82F6);
      case TrickDifficulty.advanced:
        return const Color(0xFFEF4444);
    }
  }
}

enum VisualExplanationType {
  placeValueBlocks,
  numberLineMovements,
  areaModel,
  diagonalArrows,
  baseComplementDiagram,
  percentageBars,
  digitNeighbourArrows,
  stepHighlightGrid,
}

class MathTrickStep {
  final int stepNumber;
  final String title;
  final String description;
  final String exampleCalculation;
  final String? mathNotation;

  const MathTrickStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.exampleCalculation,
    this.mathNotation,
  });
}

class WorkedExample {
  final String problem;
  final List<String> steps;
  final String finalAnswer;
  final String explanation;

  const WorkedExample({
    required this.problem,
    required this.steps,
    required this.finalAnswer,
    required this.explanation,
  });
}

class MathTrick {
  final String id;
  final String title;
  final String shortDescription;
  final TrickCollection collection;
  final TrickOperationCategory category;
  final TrickDifficulty difficulty;
  final int estimatedLearningTimeMinutes;
  final VisualExplanationType visualType;
  final String ruleOrShortcut;
  final String whenToUse;
  final String whenNotToUse;
  final String mathematicalExplanation;
  final List<WorkedExample> workedExamples;
  final List<MathTrickStep> stepByStepExplanation;
  final List<String> commonMistakes;
  final String coreMemoryRule;
  final String practiceGeneratorId;
  final String sourceNote;
  final List<String> searchTags;

  const MathTrick({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.collection,
    required this.category,
    required this.difficulty,
    required this.estimatedLearningTimeMinutes,
    required this.visualType,
    required this.ruleOrShortcut,
    required this.whenToUse,
    required this.whenNotToUse,
    required this.mathematicalExplanation,
    required this.workedExamples,
    required this.stepByStepExplanation,
    required this.commonMistakes,
    required this.coreMemoryRule,
    required this.practiceGeneratorId,
    required this.sourceNote,
    required this.searchTags,
  });

  // Legacy compatibility getters for backwards compatibility
  String get explanation => shortDescription;
  String get whyItWorks => mathematicalExplanation;
  List<MathTrickStep> get steps => stepByStepExplanation;
  String get practiceQuestion => workedExamples.isNotEmpty ? workedExamples.first.problem : '';
  String get practiceAnswer => workedExamples.isNotEmpty ? workedExamples.first.finalAnswer : '';
  List<String> get practiceOptions => workedExamples.isNotEmpty
      ? [workedExamples.first.finalAnswer, '0', '10', '100']
      : const [];
}
