import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';
import 'package:se_lab_project/services/material_service.dart';
import 'pdf_viewer_screen.dart';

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

  // --- ICONS & COLORS CONFIGURATION ---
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

  // --- DUMMY DATA FOR VIDEOS/AUDIO ---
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

  // --- STREAMS ---
  Stream<List<LearningMaterial>> get _materialsStream {
    var query = _firestore
        .collection('learning_materials')
        .orderBy('uploadDate', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => LearningMaterial.fromMap(doc.data(), doc.id))
          .where((material) {
        if (_searchQuery.isNotEmpty) {
          final matchesSearch = material.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              material.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              material.uploadedBy.toLowerCase().contains(_searchQuery.toLowerCase());
          if (!matchesSearch) return false;
        }
        if (_selectedCategory != 'All') {
          return material.category == _selectedCategory;
        }
        return true;
      }).toList();
    });
  }

  Stream<List<String>> get _categoriesStream {
    return _firestore.collection('learning_materials').snapshots().map((snapshot) {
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

  // --- FILE PATH SWITCHER LOGIC ---
  String _getFilePathForMaterial(String title, String category) {
    // 1. Check for specific titles first
    if (title.contains('Calculus')) return 'assets/pdfs/maths1.pdf';
    if (title.contains('Python')) return 'assets/pdfs/cspython.pdf';
    if (title.contains('Quantum')) return 'assets/pdfs/physics.pdf';
    if (title.contains('Data Structures')) return 'assets/pdfs/csdsa.pdf';
    if (title.contains('Algorithms')) return 'assets/pdfs/csalgorithms.pdf';
    if (title.contains('Machine')) return 'assets/pdfs/csmlf.pdf';
    if (title.contains('Networks')) return 'assets/pdfs/cscn.pdf';


    // 2. If no specific title matches, fall back to the generic CATEGORY file
    switch (category) {
      case 'Mathematics':
        return 'assets/pdfs/mathsall.pdf';
      case 'Computer Science':
        return 'assets/pdfs/csall.pdf';
      case 'Physics':
        return 'assets/pdfs/physicsall.pdf';
      default:
        return 'assets/pdfs/demo_material.pdf'; // Final fallback
    }
  }

  // --- DOWNLOAD HANDLER ---
  Future<void> _handleDownload(String materialId, String materialName, String category) async {
    try {
      // 1. Increment download count in Firebase
      await _materialService.incrementDownloads(materialId);

      // 2. Get the correct local path using the switcher above
      String assetPath = _getFilePathForMaterial(materialName, category);

      if (mounted) {
        // 3. Show the dialog with the SPECIFIC path
        _showDownloadSuccessDialog(context, materialName, assetPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- UI BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // HEADER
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
                Row(
                  children: [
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
                          child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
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
                // SEARCH BAR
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
                    onChanged: (value) => setState(() => _searchQuery = value),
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
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                          : null,
                    ),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 15),
                // CATEGORY FILTER
                SizedBox(
                  height: 50,
                  child: StreamBuilder<List<String>>(
                    stream: _categoriesStream,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox();
                      final categories = snapshot.data!;
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = _selectedCategory == category;
                          return Padding(
                            padding: EdgeInsets.only(right: 10, left: index == 0 ? 0 : 0),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedCategory = isSelected ? 'All' : category),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
                                    width: isSelected ? 0 : 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, spreadRadius: 1)]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      color: isSelected ? const Color(0xFF2563EB) : Colors.white,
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
          // CONTENT
          Expanded(
            child: StreamBuilder<Map<String, List<LearningMaterial>>>(
              stream: _groupedMaterialsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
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
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No materials found for "$_searchQuery"'
                                : 'No learning materials available',
                            style: TextStyle(color: Colors.grey[600]),
                            textAlign: TextAlign.center,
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
                      Text(
                        'Study Notes & PDFs',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[900]),
                      ),
                      const SizedBox(height: 16),
                      ..._buildStudyNotes(groupedMaterials),
                      const SizedBox(height: 24),
                      _buildVideoSection(),
                      const SizedBox(height: 24),
                      _buildAudioSection(),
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

  // --- WIDGET BUILDERS ---
  List<Widget> _buildStudyNotes(Map<String, List<LearningMaterial>> groupedMaterials) {
    return groupedMaterials.entries.map((entry) {
      final category = entry.key;
      final mats = entry.value;
      final colors = categoryColors[category] ?? categoryColors['Mathematics']!;
      final icon = categoryIcons[category] ?? '📚';

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 5, spreadRadius: 1)],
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
                      colors: [colors['color']!, colors['color']!.withOpacity(0.5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text(icon, style: const TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[900])),
                    Text('${mats.length} documents • ${_calculateTotalDownloads(mats)} total downloads',
                        style: const TextStyle(color: Color(0xFF666666))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...mats.map((item) => _buildMaterialCard(item, colors)).toList(),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildMaterialCard(LearningMaterial item, Map<String, Color> colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors['bgColor']!, colors['bgColor']!.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Icon(_getFileTypeIcon(item.type), color: Colors.grey[600]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // ON TAP: Download Logic
              onTap: () => _handleDownload(item.id, item.title, item.category),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[900])),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('${item.chapters} chapters', style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
                      const SizedBox(width: 8),
                      const Text('•', style: TextStyle(color: Colors.grey)),
                      const SizedBox(width: 8),
                      Text(item.size, style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
                      const SizedBox(width: 8),
                      Icon(Icons.download, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 2),
                      Text('${item.downloads}', style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Uploaded by: ${item.uploadedBy} • ${item.formattedDate}', style: const TextStyle(color: Color(0xFF888888), fontSize: 11)),
                ],
              ),
            ),
          ),
          // Download Button
          GestureDetector(
            onTap: () => _handleDownload(item.id, item.title, item.category),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.download, color: Color(0xFF2563EB)),
            ),
          ),
        ],
      ),
    );
  }

  // --- VIDEO & AUDIO SECTIONS ---
  Widget _buildVideoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Video Lectures', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[900])),
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming Soon!'))),
            child: const Row(children: [Text('View All', style: TextStyle(color: Color(0xFF2563EB))), Icon(Icons.chevron_right, size: 16, color: Color(0xFF2563EB))]),
          )
        ]),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 5, spreadRadius: 1)]),
          padding: const EdgeInsets.all(20),
          child: Column(children: videoResources.map((video) => _buildVideoCard(video)).toList()),
        ),
      ],
    );
  }

  Widget _buildVideoCard(VideoResource video) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFEE2E2), Color(0xFFFCE7F3)], begin: Alignment.centerLeft, end: Alignment.centerRight), borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.red[100], borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.videocam, color: Colors.red)),
        title: Text(video.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${video.duration} • ${video.views} views'),
        trailing: const Icon(Icons.play_circle_filled, color: Colors.red),
      ),
    );
  }

  Widget _buildAudioSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Audio Lectures', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[900])),
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming Soon!'))),
            child: const Row(children: [Text('View All', style: TextStyle(color: Color(0xFF2563EB))), Icon(Icons.chevron_right, size: 16, color: Color(0xFF2563EB))]),
          )
        ]),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 5, spreadRadius: 1)]),
          padding: const EdgeInsets.all(20),
          child: Column(children: audioLectures.map((audio) => _buildAudioCard(audio)).toList()),
        ),
      ],
    );
  }

  Widget _buildAudioCard(AudioLecture audio) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFAF5FF), Color(0xFFEFF6FF)], begin: Alignment.centerLeft, end: Alignment.centerRight), borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Container(width: 50, height: 50, decoration: BoxDecoration(color: Colors.blue[100], borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.headphones, color: Colors.blue)),
        title: Text(audio.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${audio.episodes} episodes • ${audio.duration}'),
        trailing: const Icon(Icons.play_circle_filled, color: Colors.blue),
      ),
    );
  }

  // --- HELPERS ---
  int _calculateTotalDownloads(List<LearningMaterial> materials) {
    return materials.fold(0, (sum, material) => sum + material.downloads);
  }

  IconData _getFileTypeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'PDF': return Icons.picture_as_pdf;
      case 'PPT': return Icons.slideshow;
      case 'DOCX': return Icons.description;
      case 'VIDEO': return Icons.video_library;
      case 'AUDIO': return Icons.audiotrack;
      default: return Icons.insert_drive_file;
    }
  }

  // --- CUSTOM POPUP DIALOG (CLEAN VERSION) ---
  void _showDownloadSuccessDialog(BuildContext context, String fileName, String assetPath) {
    const Color themeColor = Color(0xFF2563EB);
    final Color lightThemeColor = const Color(0xFFE3F2FD);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        contentPadding: EdgeInsets.zero,
        titlePadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: themeColor, width: 3),
        ),
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: themeColor,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]),
                child: const Center(child: Icon(Icons.file_download_done_rounded, size: 32, color: themeColor)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Download\nComplete!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.check_circle, color: Colors.white, size: 14), SizedBox(width: 6), Text('SAVED TO DEVICE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10))]),
                  ),
                ]),
              ),
            ],
          ),
        ),
        content: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: lightThemeColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: themeColor.withOpacity(0.3))),
                child: Column(
                  children: [
                    const Icon(Icons.description, color: themeColor, size: 30),
                    const SizedBox(height: 8),
                    Text(fileName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text('Ready for offline viewing', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)), border: Border.all(color: Colors.grey[200]!)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PdfViewerScreen(assetPath: assetPath, title: fileName),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_outlined, color: themeColor),
                  label: const Text('Open File', style: TextStyle(color: themeColor, fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: themeColor))),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: themeColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 3),
                  child: const Text('GOT IT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
