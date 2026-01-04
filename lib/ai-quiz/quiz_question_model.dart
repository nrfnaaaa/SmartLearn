class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String subject;
  final String difficulty;

  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.subject,
    required this.difficulty,
  });

  /// Factory constructor to create a QuizQuestion from Firestore
  factory QuizQuestion.fromFirestore(
      Map<String, dynamic> data,
      String documentId,
      ) {
    return QuizQuestion(
      id: documentId,
      question: data['question'] as String,
      options: List<String>.from(data['options']),
      correctAnswer: data['correctAnswer'] as int,
      subject: data['subject'] as String,
      difficulty: data['difficulty'] as String,
    );
  }
}
