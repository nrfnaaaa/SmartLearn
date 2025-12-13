import 'package:flutter/material.dart';

// 1. Data Models (Equivalent to your interfaces)
class LearningMaterial {
  final String id;
  final String title;
  final String category;
  final int chapters;
  final String size;

  LearningMaterial({
    required this.id,
    required this.title,
    required this.category,
    required this.chapters,
    required this.size,
  });
}

// Helper class to store color themes
class CategoryColorInfo {
  final List<Color> gradientColors;
  final List<Color> bgColors;

  CategoryColorInfo({required this.gradientColors, required this.bgColors});
}

class LearningMaterialsPage extends StatelessWidget {
  final List<LearningMaterial> materials;
  final VoidCallback onBack;

  LearningMaterialsPage({
    super.key,
    required this.materials,
    required this.onBack,
  });

  // 2. Static Data & Configuration
  final Map<String, String> categoryIcons = {
    'Mathematics': '📐',
    'Computer Science': '💻',
    'Physics': '⚛️',
    'Chemistry': '🧪',
    'Biology': '🧬',
    'English': '📚',
  };

  final Map<String, CategoryColorInfo> categoryColors = {
    'Mathematics': CategoryColorInfo(
      gradientColors: [Colors.blue.shade500, Colors.blue.shade600],
      bgColors: [Colors.blue.shade50, Colors.blue.shade100],
    ),
    'Computer Science': CategoryColorInfo(
      gradientColors: [Colors.purple.shade500, Colors.purple.shade600],
      bgColors: [Colors.purple.shade50, Colors.purple.shade100],
    ),
    'Physics': CategoryColorInfo(
      gradientColors: [Colors.green.shade500, Colors.green.shade600],
      bgColors: [Colors.green.shade50, Colors.green.shade100],
    ),
    'Chemistry': CategoryColorInfo(
      gradientColors: [Colors.orange.shade500, Colors.orange.shade600],
      bgColors: [Colors.orange.shade50, Colors.orange.shade100],
    ),
    'Biology': CategoryColorInfo(
      gradientColors: [Colors.pink.shade500, Colors.pink.shade600],
      bgColors: [Colors.pink.shade50, Colors.pink.shade100],
    ),
    'English': CategoryColorInfo(
      gradientColors: [Colors.indigo.shade500, Colors.indigo.shade600],
      bgColors: [Colors.indigo.shade50, Colors.indigo.shade100],
    ),
  };

  final List<Map<String, String>> videoResources = [
    {
      'title': 'Introduction to Calculus',
      'duration': '45:30',
      'views': '12.5K',
    },
    {
      'title': 'Data Structures Explained',
      'duration': '52:15',
      'views': '18.2K',
    },
    {'title': 'Physics Problem Solving', 'duration': '38:45', 'views': '9.8K'},
    {'title': 'Chemistry Lab Techniques', 'duration': '41:20', 'views': '7.3K'},
  ];

  final List<Map<String, dynamic>> audioLectures = [
    {
      'title': 'Mathematics Podcast Series',
      'episodes': 24,
      'duration': '8h 30m',
    },
    {'title': 'CS Career Tips', 'episodes': 18, 'duration': '6h 15m'},
    {
      'title': 'Science Explained Simply',
      'episodes': 32,
      'duration': '12h 45m',
    },
  ];

  void handleDownload(BuildContext context, String materialName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Download"),
        content: Text(
          "Downloading: $materialName\n\nIn a real app, this would download the PDF file.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Group materials logic
    final groupedMaterials = <String, List<LearningMaterial>>{};
    for (var material in materials) {
      if (!groupedMaterials.containsKey(material.category)) {
        groupedMaterials[material.category] = [];
      }
      groupedMaterials[material.category]!.add(material);
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- Header ---
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade600, Colors.purple.shade600],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Back Button
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: onBack,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          "Learning Materials",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Download study materials and access multimedia resources",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Content ---
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Study Notes Section ---
                  const Text(
                    "Study Notes & PDFs",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  ...groupedMaterials.entries.map((entry) {
                    final category = entry.key;
                    final mats = entry.value;
                    final colorInfo =
                        categoryColors[category] ??
                        categoryColors['Mathematics']!;
                    final icon = categoryIcons[category] ?? '📚';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: colorInfo.gradientColors,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  icon,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    "${mats.length} documents",
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...mats.map(
                            (item) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: colorInfo.bgColors,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.description,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          "${item.chapters} chapters • ${item.size}",
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        handleDownload(context, item.title),
                                    icon: const Icon(
                                      Icons.download,
                                      color: Colors.grey,
                                    ),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // --- Video Resources ---
                  _buildSectionHeader("Video Lectures"),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      children: videoResources
                          .map(
                            (video) => _buildResourceItem(
                              icon: Icons.play_circle_fill,
                              iconGradient: [
                                Colors.red.shade500,
                                Colors.pink.shade500,
                              ],
                              bgGradient: [
                                Colors.red.shade50,
                                Colors.pink.shade50,
                              ],
                              title: video['title']!,
                              subtitle:
                                  "${video['duration']} • ${video['views']} views",
                            ),
                          )
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- Audio Lectures ---
                  _buildSectionHeader("Audio Lectures"),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      children: audioLectures
                          .map(
                            (audio) => _buildResourceItem(
                              icon: Icons.headphones,
                              iconGradient: [
                                Colors.purple.shade500,
                                Colors.blue.shade500,
                              ],
                              bgGradient: [
                                Colors.purple.shade50,
                                Colors.blue.shade50,
                              ],
                              title: audio['title']!,
                              subtitle:
                                  "${audio['episodes']} episodes • ${audio['duration']}",
                            ),
                          )
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- Study Tips ---
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.yellow.shade50, Colors.orange.shade50],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.yellow.shade500,
                                Colors.orange.shade500,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.menu_book,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Study Tips",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...[
                                "Download materials for offline access",
                                "Review videos before attempting quizzes",
                                "Take notes while listening to audio lectures",
                                "Practice regularly with adaptive quizzes",
                              ].map(
                                (tip) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    "• $tip",
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- Storage Info ---
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Downloaded Materials",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              "8.6 / 50 GB",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: 0.172, // 17.2%
                            minHeight: 12,
                            backgroundColor: Colors.grey[200],
                            color: Colors
                                .blue, // Simple color, or wrap in ShaderMask for gradient
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widgets
  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.chevron_right, size: 16),
          label: const Text("View All"),
          iconAlignment: IconAlignment.end, // Puts icon on right side
        ),
      ],
    );
  }

  Widget _buildResourceItem({
    required IconData icon,
    required List<Color> iconGradient,
    required List<Color> bgGradient,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: bgGradient),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: iconGradient,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey[400]),
        ],
      ),
    );
  }
}
