import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';
import 'package:se_lab_project/services/material_service.dart';

class LearningMaterialsPage extends StatefulWidget {
  final AppUser user;
  final VoidCallback onBack;

  const LearningMaterialsPage({
    Key? key,
    required this.user,
    required this.onBack,
  }) : super(key: key);

  @override
  _LearningMaterialsPageState createState() => _LearningMaterialsPageState();
}

class _LearningMaterialsPageState extends State<LearningMaterialsPage> {
  final MaterialService _materialService = MaterialService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedCategory = 'All';
  String _searchQuery = '';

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

  // Get all materials (for students)
  Stream<List<LearningMaterial>> get _materialsStream {
    var query = _firestore
        .collection('learning_materials')
        .orderBy('uploadDate', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
          .where((material) {
        // Filter by search query
        if (_searchQuery.isNotEmpty) {
          final matchesSearch = material.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
              material.category
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              material.uploadedBy
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase());
          if (!matchesSearch) return false;
        }

        // Filter by category
        if (_selectedCategory != 'All') {
          return material.category == _selectedCategory;
        }

        return true;
      }).toList();
    });
  }

  // Get all unique categories
  Stream<List<String>> get _categoriesStream {
    return _firestore
        .collection('learning_materials')
        .snapshots()
        .map((snapshot) {
      final categories = <String>{'All'};
      for (var doc in snapshot.docs) {
        final category = doc.data()['category'] as String?;
        if (category != null) {
          categories.add(category);
        }
      }
      return categories.toList();
    });
  }

  // Group materials by category
  Stream<Map<String, List<LearningMaterial>>> get _groupedMaterialsStream {
    return _materialsStream.map((materials) {
      final groupedMaterials = <String, List<LearningMaterial>>{};
      for (final material in materials) {
        groupedMaterials.putIfAbsent(material.category, () => []);
        groupedMaterials[material.category]!.add(material);
      }
      return groupedMaterials;
    });
  }

  Future<void> _handleDownload(String materialId, String materialName) async {
    try {
      // Increment download count in Firestore
      await _materialService.incrementDownloads(materialId);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Download Started'),
          content: Text('Downloading: $materialName\n\nDownload count will be updated.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Download Error'),
          content: Text('Error downloading: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header Box - MODIFIED SECTION
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                // First Row: Back Arrow and Title
                Row(
                  children: [
                    // iOS-STYLE ARROW BACK BUTTON
                    GestureDetector(
                      onTap: widget.onBack,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    // Page Title
                    Expanded(
                      child: Text(
                        'Learning Materials',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search materials...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                      prefixIcon: Container(
                        margin: const EdgeInsets.only(left: 4),
                        child: Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.8), size: 22),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                        icon: Icon(Icons.clear_rounded, color: Colors.white.withOpacity(0.8)),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                          : null,
                    ),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),

                const SizedBox(height: 15),

                // Category Filter Section
                SizedBox(
                  height: 50,
                  child: StreamBuilder<List<String>>(
                    stream: _categoriesStream,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const SizedBox();
                      }

                      final categories = snapshot.data!;
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = _selectedCategory == category;

                          return Padding(
                            padding: EdgeInsets.only(
                              right: 10,
                              left: index == 0 ? 0 : 0,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCategory = isSelected ? 'All' : category;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
                                    width: isSelected ? 0 : 1.5,
                                  ),
                                  boxShadow: isSelected ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ] : null,
                                ),
                                child: Center(
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      color: isSelected ? Color(0xFF2563EB) : Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Content Section
          Expanded(
            child: StreamBuilder<Map<String, List<LearningMaterial>>>(
              stream: _groupedMaterialsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Text(
                        'Error loading materials: ${snapshot.error}',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                final groupedMaterials = snapshot.data ?? {};

                if (groupedMaterials.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open, size: 60, color: Colors.grey[400]),
                          SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No materials found for "$_searchQuery"'
                                : 'No learning materials available',
                            style: TextStyle(color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Lecturers will upload materials soon',
                            style: TextStyle(color: Colors.grey[500], fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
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
                                            '${mats.length} documents • ${_calculateTotalDownloads(mats)} total downloads',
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
                                            child: Icon(_getFileTypeIcon(item.type), color: Colors.grey[600]),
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
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Text(
                                                      '${item.chapters} chapters',
                                                      style: const TextStyle(
                                                        color: Color(0xFF666666),
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      '•',
                                                      style: TextStyle(color: Colors.grey[400]),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      item.size,
                                                      style: const TextStyle(
                                                        color: Color(0xFF666666),
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      '•',
                                                      style: TextStyle(color: Colors.grey[400]),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Icon(Icons.download, size: 12, color: Colors.grey[600]),
                                                    const SizedBox(width: 2),
                                                    Text(
                                                      '${item.downloads}',
                                                      style: const TextStyle(
                                                        color: Color(0xFF666666),
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Uploaded by: ${item.uploadedBy} • ${item.formattedDate}',
                                                  style: const TextStyle(
                                                    color: Color(0xFF888888),
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => _handleDownload(item.id, item.title),
                                            child: Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: const Icon(Icons.download, color: Color(0xFF2563EB)),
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

                      // Video Resources (static for now)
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
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Video library - Coming Soon!')),
                                  );
                                },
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
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Playing: ${video.title}')),
                                        );
                                      },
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
                                            const Icon(Icons.play_circle_filled, color: Color(0xFFEF4444), size: 30),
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

                      // Audio Lectures (static for now)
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
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Audio library - Coming Soon!')),
                                  );
                                },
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
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Playing: ${audio.title}')),
                                        );
                                      },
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
                                            const Icon(Icons.play_circle_filled, color: Color(0xFF8B5CF6), size: 30),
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
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  int _calculateTotalDownloads(List<LearningMaterial> materials) {
    return materials.fold(0, (sum, material) => sum + material.downloads);
  }

  IconData _getFileTypeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'PDF':
        return Icons.picture_as_pdf;
      case 'PPT':
        return Icons.slideshow;
      case 'DOCX':
        return Icons.description;
      case 'VIDEO':
        return Icons.video_library;
      case 'AUDIO':
        return Icons.audiotrack;
      default:
        return Icons.insert_drive_file;
    }
  }
}