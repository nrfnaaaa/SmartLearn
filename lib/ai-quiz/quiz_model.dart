class QuizQuestion {
  final String id;
  final String topic;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String difficulty; // Easy, Medium, Hard

  QuizQuestion({
    required this.id,
    required this.topic,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> data, String id) {
    return QuizQuestion(
      id: id,
      topic: data['topic'],
      question: data['question'],
      options: List<String>.from(data['options']),
      correctAnswerIndex: data['correctAnswerIndex'],
      difficulty: data['difficulty'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'topic': topic,
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'difficulty': difficulty,
    };
  }
}
