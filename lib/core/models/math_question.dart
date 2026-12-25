enum QuestionInputType { mcq, numeric, trueFalse }

class MathQuestion {
  final String id;
  final String expression;
  final String correctAnswer;
  final List<String> options;
  final String explanation;
  final String topic;
  final String difficulty;
  final QuestionInputType inputType;

  const MathQuestion({
    required this.id,
    required this.expression,
    required this.correctAnswer,
    required this.options,
    required this.explanation,
    required this.topic,
    this.difficulty = 'Medium',
    this.inputType = QuestionInputType.mcq,
  });
}
