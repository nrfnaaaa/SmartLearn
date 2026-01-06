class AnalyticsData {
  final double avgScore;
  final int totalQuizzes;
  final double improvement;
  final double avgTime;

  final List<double> performanceOverTime;
  final Map<String, double> topicPerformance;
  final Map<String, double> difficultyDistribution;

  final List<String> strongTopics;
  final List<String> weakTopics;
  final List<RecentActivity> recentActivities;

  AnalyticsData({
    required this.avgScore,
    required this.totalQuizzes,
    required this.improvement,
    required this.avgTime,
    required this.performanceOverTime,
    required this.topicPerformance,
    required this.difficultyDistribution,
    required this.strongTopics,
    required this.weakTopics,
    required this.recentActivities,
  });
}

class RecentActivity {
  final String topic;
  final String difficulty;
  final String date;
  final int score;
  final int total;

  RecentActivity({
    required this.topic,
    required this.difficulty,
    required this.date,
    required this.score,
    required this.total,
  });
}
