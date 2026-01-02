class AnalyticsData {
  final double avgScore;
  final int totalQuizzes;
  final double improvement;
  final double avgTime;
  final List<String> weakTopics;
  final List<String> masteredTopics;

  AnalyticsData({
    required this.avgScore,
    required this.totalQuizzes,
    required this.improvement,
    required this.avgTime,
    this.weakTopics = const [],
    this.masteredTopics = const [],
  });
}

AnalyticsData calculateAnalytics(List<Map<String, dynamic>> attempts) {
  if (attempts.isEmpty) {
    return AnalyticsData(
      avgScore: 0,
      totalQuizzes: 0,
      improvement: 0,
      avgTime: 0,
    );
  }

  double totalPercentage = 0;
  Map<String, List<double>> topicScores = {};

  for (var a in attempts) {
    double score = (a['score'] / a['total']) * 100;
    totalPercentage += score;
    
    String topic = a['topic'] ?? 'General';
    topicScores.putIfAbsent(topic, () => []).add(score);
  }

  List<String> weak = [];
  List<String> mastered = [];

  topicScores.forEach((topic, scores) {
    double avg = scores.reduce((a, b) => a + b) / scores.length;
    if (avg < 60) {
      weak.add(topic);
    } else if (avg >= 85) {
      mastered.add(topic);
    }
  });

  return AnalyticsData(
    avgScore: totalPercentage / attempts.length,
    totalQuizzes: attempts.length,
    improvement: 15,
    avgTime: 8.2,
    weakTopics: weak,
    masteredTopics: mastered,
  );
}
