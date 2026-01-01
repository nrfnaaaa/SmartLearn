import '../models/quiz_model.dart';

class QuizService {
  /// Mock quiz data (can be replaced with Firebase)
  static final List<QuizQuestion> _questions = [
    QuizQuestion(
      id: '1',
      topic: 'Physics',
      question: 'What is the unit of force?',
      options: ['Joule', 'Pascal', 'Newton', 'Watt'],
      correctAnswerIndex: 2,
      difficulty: 'Easy',
    ),
    QuizQuestion(
      id: '2',
      topic: 'Physics',
      question: 'Which law explains action and reaction?',
      options: [
        'Newton’s First Law',
        'Newton’s Second Law',
        'Newton’s Third Law',
        'Law of Gravitation'
      ],
      correctAnswerIndex: 2,
      difficulty: 'Medium',
    ),
    QuizQuestion(
      id: '3',
      topic: 'Mathematics',
      question: 'What is the derivative of x²?',
      options: ['x', '2x', 'x²', '2'],
      correctAnswerIndex: 1,
      difficulty: 'Easy',
    ),
  ];

  /// Get quiz by topic & difficulty
  static List<QuizQuestion> getQuiz({
    required String topic,
    required String difficulty,
  }) {
    return _questions
        .where((q) =>
    q.topic == topic &&
        q.difficulty.toLowerCase() == difficulty.toLowerCase())
        .toList();
  }

  /// AI-like adaptive difficulty logic
  static String adaptDifficulty({
    required int correctAnswers,
    required int totalQuestions,
  }) {
    double score = correctAnswers / totalQuestions;

    if (score >= 0.8) {
      return 'Hard';
    } else if (score >= 0.5) {
      return 'Medium';
    } else {
      return 'Easy';
    }
  }
}
