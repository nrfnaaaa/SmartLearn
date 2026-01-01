import 'package:flutter/material.dart';

class AIQuizScreen extends StatefulWidget {
  const AIQuizScreen({super.key});

  @override
  State<AIQuizScreen> createState() => _AIQuizScreenState();
}

class _AIQuizScreenState extends State<AIQuizScreen> {
  String? selectedTopic;
  String? selectedDifficulty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        leading: const BackButton(color: Colors.white),
        title: const Text("Start a Quiz"),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A6CF7), Color(0xFF9A00FF)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Choose a topic and difficulty level to begin your adaptive learning journey",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            _aiRecommendationCard(),
            const SizedBox(height: 24),

            const Text("Select Topic",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            _topicCard("Mathematics", "Strong", Icons.calculate,
                const Color(0xFFEAF2FF)),
            _topicCard("Computer Science", "Strong", Icons.computer,
                const Color(0xFFF3ECFF)),
            _topicCard("Physics", "Practice", Icons.science,
                const Color(0xFFEFFFF4)),
            _topicCard("Chemistry", "Practice", Icons.biotech,
                const Color(0xFFFFF3E5)),
            _topicCard("Biology", null, Icons.biotech_outlined,
                const Color(0xFFFFEFF3)),
            _topicCard("English", null, Icons.menu_book,
                const Color(0xFFEFF4FF)),

            const SizedBox(height: 24),
            const Text("Or Choose Difficulty",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            _difficultyCard("Easy", "Perfect for beginners", Colors.green),
            _difficultyCard("Medium", "Challenge yourself", Colors.orange),
            _difficultyCard("Hard", "Expert level", Colors.red),
            _adaptiveCard(),
          ],
        ),
      ),
    );
  }

  Widget _aiRecommendationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9A00FF), Color(0xFFFF3D9A)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("AI Recommendation",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text(
                  "Based on your recent performance, we recommend practicing Physics at Medium difficulty",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white),
                  child: const Text("Start Recommended Quiz",
                      style: TextStyle(color: Colors.black)),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topicCard(
      String title, String? tag, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => setState(() => selectedTopic = title),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selectedTopic == title
                  ? Colors.blue
                  : Colors.transparent,
              width: 2),
        ),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                if (tag != null)
                  Text(tag,
                      style: TextStyle(
                          color: tag == "Strong"
                              ? Colors.green
                              : Colors.orange)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _difficultyCard(String title, String subtitle, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.flash_on, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => setState(() => selectedDifficulty = title),
            child: const Text("Start"),
          )
        ],
      ),
    );
  }

  Widget _adaptiveCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: const [
          Icon(Icons.psychology, color: Colors.blue),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Adaptive Difficulty\nOur AI will automatically adjust question difficulty based on your answers to provide the optimal learning experience.",
            ),
          ),
        ],
      ),
    );
  }
}
