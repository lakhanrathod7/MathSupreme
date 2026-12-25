class MathTrickStep {
  final int stepNumber;
  final String title;
  final String description;
  final String exampleCalculation;

  const MathTrickStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.exampleCalculation,
  });
}

class MathTrick {
  final String id;
  final String title;
  final String category;
  final String shortDescription;
  final String explanation;
  final String whyItWorks;
  final List<MathTrickStep> steps;
  final String practiceQuestion;
  final String practiceAnswer;
  final List<String> practiceOptions;

  const MathTrick({
    required this.id,
    required this.title,
    required this.category,
    required this.shortDescription,
    required this.explanation,
    required this.whyItWorks,
    required this.steps,
    required this.practiceQuestion,
    required this.practiceAnswer,
    required this.practiceOptions,
  });
}
