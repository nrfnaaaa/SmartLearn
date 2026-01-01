import 'package:flutter/material.dart';
import 'models.dart';

class LearningMaterialsPage extends StatelessWidget {
  final List<LearningMaterial> materials;
  final AppUser user;
  final VoidCallback? onBack;
  final VoidCallback? onLogout;

  static const Map<String, String> categoryIcons = {
    'Mathematics': '📐',
    'Computer Science': '💻',
    'Physics': '⚛️',
    'Chemistry': '🧪',
    'Biology': '🧬',
    'English': '📚',
  };

  static const Map<String, Map<String, Color>> categoryColors = {
    'Mathematics': {'color': Colors.blue, 'bgColor': Color(0xFFEFF6FF)},
    'Computer Science': {'color': Colors.purple, 'bgColor': Color(0xFFF5F3FF)},
    'Physics': {'color': Colors.green, 'bgColor': Color(0xFFF0FDF4)},
    'Chemistry': {'color': Colors.orange, 'bgColor': Color(0xFFFFF7ED)},
    'Biology': {'color': Colors.pink, 'bgColor': Color(0xFFFDF2F8)},
    'English': {'color': Colors.indigo, 'bgColor': Color(0xFFEEF2FF)},
  };

  final List<VideoResource> videoResources = [
    VideoResource(title: 'Introduction to Calculus', duration: '45:30', views: '12.5K'),
    VideoResource(title: 'Data Structures Explained', duration: '52:15', views: '18.2K'),
    VideoResource(title: 'Physics Problem Solving', duration: '38:45', views: '9.8K'),
    VideoResource(title: 'Chemistry Lab Techniques', duration: '41:20', views: '7.3K'),
  ];

  final List<AudioLecture> audioLectures = [
    AudioLecture(title: 'Mathematics Podcast Series', episodes: 24, duration: '8h 30m'),
    AudioLecture(title: 'CS Career Tips', episodes: 18, duration: '6h 15m'),
    AudioLecture(title: 'Science Explained Simply', episodes: 32, duration: '12h 45m'),
  ];

  LearningMaterialsPage({
    super.key,
    required this.materials,
    required this.user,
    this.onBack,
    this.onLogout,
  });

  void _handleDownload(BuildContext context, String materialName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Download'),
        content: Text('Downloading: $materialName\n\nIn a real app, this would download the PDF file to your device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Group materials by category
    final groupedMaterials = <String, List<LearningMaterial>>{};
    for (final material in materials) {
      groupedMaterials.putIfAbsent(material.category, () => []);
      groupedMaterials[material.category]!.add(material);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB),
        elevation: 0,
        leading: onBack != null
            ? IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: onBack,
        )
            : null,
        title: const Text(
          'Learning Materials',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (onLogout != null)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: onLogout,
              tooltip: 'Logout',
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Welcome Header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(51),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(Icons.person, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome,',
                            style: TextStyle(
                              color: Colors.white.withAlpha(229),
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            user.fullName.isNotEmpty ? user.fullName : 'Student',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user.role,
                            style: TextStyle(
                              color: Colors.white.withAlpha(204),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Access all your study materials and multimedia resources',
                    style: TextStyle(
                      color: Colors.white.withAlpha(229),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Study Notes Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Study Notes & PDFs',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[900],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...groupedMaterials.entries.map((entry) {
                        final category = entry.key;
                        final mats = entry.value;
                        final colors = categoryColors[category] ?? categoryColors['Mathematics']!;
                        final icon = categoryIcons[category] ?? '📚';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(13),
                                blurRadius: 5,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [colors['color']!, Color.alphaBlend(const Color(0xCC000000), colors['color']!)],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        icon,
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[900],
                                        ),
                                      ),
                                      Text(
                                        '${mats.length} documents',
                                        style: const TextStyle(
                                          color: Color(0xFF666666),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...mats.map((item) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [colors['bgColor']!, Color.alphaBlend(const Color(0xCC000000), colors['bgColor']!)],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Icon(Icons.description, color: Colors.grey[600]),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.grey[900],
                                              ),
                                            ),
                                            Text(
                                              '${item.chapters} chapters • ${item.size}',
                                              style: const TextStyle(
                                                color: Color(0xFF666666),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _handleDownload(context, item.title),
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.download, color: Color(0xFF666666)),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Video Resources
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Video Lectures',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Row(
                              children: [
                                Text(
                                  'View All',
                                  style: TextStyle(color: Color(0xFF2563EB)),
                                ),
                                Icon(Icons.chevron_right, size: 16, color: Color(0xFF2563EB)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(13),
                              blurRadius: 5,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: videoResources.map((video) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFEE2E2), Color(0xFFFCE7F3)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {},
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [Color(0xFFEF4444), Color(0xFFEC4899)],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            borderRadius: BorderRadius.all(Radius.circular(12)),
                                          ),
                                          child: const Icon(Icons.videocam, color: Colors.white, size: 32),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                video.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF333333),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Text(
                                                    video.duration,
                                                    style: const TextStyle(color: Color(0xFF666666)),
                                                  ),
                                                  const Text(' • ', style: TextStyle(color: Color(0xFF666666))),
                                                  Text(
                                                    '${video.views} views',
                                                    style: const TextStyle(color: Color(0xFF666666)),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.chevron_right, color: Color(0xFF999999)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Audio Lectures
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Audio Lectures',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Row(
                              children: [
                                Text(
                                  'View All',
                                  style: TextStyle(color: Color(0xFF2563EB)),
                                ),
                                Icon(Icons.chevron_right, size: 16, color: Color(0xFF2563EB)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(13),
                              blurRadius: 5,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: audioLectures.map((audio) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFAF5FF), Color(0xFFEFF6FF)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {},
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            borderRadius: BorderRadius.all(Radius.circular(12)),
                                          ),
                                          child: const Icon(Icons.headphones, color: Colors.white, size: 32),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                audio.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF333333),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Text(
                                                    '${audio.episodes} episodes',
                                                    style: const TextStyle(color: Color(0xFF666666)),
                                                  ),
                                                  const Text(' • ', style: TextStyle(color: Color(0xFF666666))),
                                                  Text(
                                                    audio.duration,
                                                    style: const TextStyle(color: Color(0xFF666666)),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.chevron_right, color: Color(0xFF999999)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Study Tips
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFFEFCE8), Color(0xFFFFF7ED)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFEAB308), Color(0xFFF97316)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: const Icon(Icons.menu_book, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Study Tips',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF333333),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 4),
                                    child: Text('• Download materials for offline access',
                                        style: TextStyle(color: Color(0xFF666666))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 4),
                                    child: Text('• Review videos before attempting quizzes',
                                        style: TextStyle(color: Color(0xFF666666))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 4),
                                    child: Text('• Take notes while listening to audio lectures',
                                        style: TextStyle(color: Color(0xFF666666))),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 4),
                                    child: Text('• Practice regularly with adaptive quizzes',
                                        style: TextStyle(color: Color(0xFF666666))),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Storage Info
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(13),
                          blurRadius: 5,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              'Downloaded Materials',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF333333),
                              ),
                            ),
                            Text(
                              '8.6 / 50 GB',
                              style: TextStyle(color: Color(0xFF666666)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const FractionallySizedBox(
                            widthFactor: 0.172,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.all(Radius.circular(6)),
                              ),
                            ),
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
}