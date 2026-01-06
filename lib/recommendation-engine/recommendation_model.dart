// Existing model from your friend
class QuizRecommendation {
  final String topic;
  final String difficulty;
  final String reason;

  QuizRecommendation({
    required this.topic,
    required this.difficulty,
    required this.reason,
  });
}

// New model for AI recommendations screen
class AIRecommendation {
  final String subject;
  final String priority; // HIGH, MEDIUM, LOW
  final String description;
  final int currentScore;
  final int targetScore;
  final String recommendedDifficulty;

  AIRecommendation({
    required this.subject,
    required this.priority,
    required this.description,
    required this.currentScore,
    required this.targetScore,
    required this.recommendedDifficulty,
  });
}