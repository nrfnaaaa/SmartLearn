// quiz_question_model.dart
class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String subject;
  final String difficulty;
  final String lecturerId;

  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.subject,
    required this.difficulty,
    required this.lecturerId,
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
      lecturerId: data['lecturerId'] as String,
    );
  }

  /// Convert QuizQuestion to a Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'subject': subject,
      'difficulty': difficulty,
      'lecturerId': lecturerId,
      'createdAt': DateTime.now(),
    };
  }

  /// Create a copy of QuizQuestion with updated fields
  QuizQuestion copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? correctAnswer,
    String? subject,
    String? difficulty,
    String? lecturerId,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      subject: subject ?? this.subject,
      difficulty: difficulty ?? this.difficulty,
      lecturerId: lecturerId ?? this.lecturerId,
    );
  }

  @override
  String toString() {
    return 'QuizQuestion(id: $id, question: $question, options: $options, correctAnswer: $correctAnswer, subject: $subject, difficulty: $difficulty, lecturerId: $lecturerId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is QuizQuestion &&
        other.id == id &&
        other.question == question &&
        other.options == options &&
        other.correctAnswer == correctAnswer &&
        other.subject == subject &&
        other.difficulty == difficulty &&
        other.lecturerId == lecturerId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    question.hashCode ^
    options.hashCode ^
    correctAnswer.hashCode ^
    subject.hashCode ^
    difficulty.hashCode ^
    lecturerId.hashCode;
  }
}