// lib/lecturer_learning_materials_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';

class LecturerLearningMaterialsPage extends StatefulWidget {
  final List<LearningMaterial> materials;
  final Function(LearningMaterial) onUpload;
  final Function(String) onDelete;
  final Function(String) onNavigate;
  final VoidCallback onBack;
  final VoidCallback? onLogout;
  final String currentUserId; // Added: current user ID
  final String currentUserName; // Added: current user name

  const LecturerLearningMaterialsPage({
    super.key,
    required this.materials,
    required this.onUpload,
    required this.onDelete,
    required this.onNavigate,
    required this.onBack,
    this.onLogout,
    required this.currentUserId, // Added
    required this.currentUserName, // Added
  });

  @override
  State<LecturerLearningMaterialsPage> createState() => _LecturerLearningMaterialsPageState();
}

class _LecturerLearningMaterialsPageState extends State<LecturerLearningMaterialsPage> {
  bool _showUploadForm = false;
  final _formKey = GlobalKey<FormState>();

  // Form state variables
  String _title = '';
  String _category = 'Mathematics';
  String _size = '0 MB';
  int _chapters = 0;
  String _materialType = 'PDF';

  // Category options
  final List<String> _categories = [
    'Mathematics',
    'Computer Science',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'History',
    'Geography',
    'Economics',
    'Business'
  ];

  // Material type options
  final List<String> _materialTypes = ['PDF', 'DOC', 'PPT', 'ZIP', 'Other'];

  // Size options
  final List<String> _sizeOptions = ['0-5 MB', '5-10 MB', '10-20 MB', '20-50 MB', '50+ MB'];

  Color _getCategoryColor(String category) {
    final colors = {
      'Mathematics': const Color(0xFFEFF6FF),
      'Computer Science': const Color(0xFFF5F3FF),
      'Physics': const Color(0xFFF0FDF4),
      'Chemistry': const Color(0xFFFFF7ED),
      'Biology': const Color(0xFFFDF2F8),
      'English': const Color(0xFFEEF2FF),
      'History': const Color(0xFFFEF3C7),
      'Geography': const Color(0xFFDCFCE7),
      'Economics': const Color(0xFFFCE7F3),
      'Business': const Color(0xFFE0E7FF),
    };
    return colors[category] ?? Colors.grey[100]!;
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final material = LearningMaterial(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _title,
        category: _category,
        type: _materialType,
        size: _size,
        chapters: _chapters,
        uploadDate: Timestamp.now(),
        downloads: 0,
        uploadedBy: widget.currentUserName,
        uploadedById: widget.currentUserId,
      );

      widget.onUpload(material);

      // Reset form
      _formKey.currentState!.reset();
      setState(() {
        _showUploadForm = false;
        _title = '';
        _category = 'Mathematics';
        _size = '0-5 MB';
        _chapters = 0;
        _materialType = 'PDF';
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Material uploaded successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // Calculate this month's uploads
  int _getThisMonthUploads() {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    return widget.materials.where((material) {
      final uploadDate = material.uploadDate.toDate();
      return uploadDate.month == currentMonth && uploadDate.year == currentYear;
    }).length;
  }

  // Get most popular category
  String _getMostPopularCategory() {
    if (widget.materials.isEmpty) return 'N/A';

    final categoryCounts = <String, int>{};
    for (var material in widget.materials) {
      categoryCounts[material.category] = (categoryCounts[material.category] ?? 0) + 1;
    }

    final mostPopular = categoryCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
    return mostPopular.key;
  }

  @override
  Widget build(BuildContext context) {
    final totalDownloads = widget.materials.fold(0, (sum, m) => sum + m.downloads);
    final thisMonthUploads = _getThisMonthUploads();
    final mostPopularCategory = _getMostPopularCategory();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: widget.onBack,
        ),
        title: const Text(
          'Learning Materials',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (widget.onLogout != null)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: widget.onLogout,
              tooltip: 'Logout',
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Upload Button
                  Material(
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _showUploadForm = !_showUploadForm;
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x4D2563EB),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _showUploadForm ? Icons.close : Icons.cloud_upload,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _showUploadForm ? 'Cancel Upload' : 'Upload New Material',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Upload Form
                  if (_showUploadForm)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(25),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Material Details',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[900],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Title Field
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Material Title',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.title),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a title';
                                }
                                if (value.length < 3) {
                                  return 'Title must be at least 3 characters';
                                }
                                return null;
                              },
                              onSaved: (value) => _title = value!,
                            ),

                            const SizedBox(height: 16),

                            // Category Dropdown
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.category),
                              ),
                              value: _category,
                              items: _categories.map((category) {
                                return DropdownMenuItem(
                                  value: category,
                                  child: Text(category),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _category = value!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select a category';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            Row(
                              children: [
                                // Material Type Dropdown
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    decoration: InputDecoration(
                                      labelText: 'File Type',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(Icons.insert_drive_file),
                                    ),
                                    value: _materialType,
                                    items: _materialTypes.map((type) {
                                      return DropdownMenuItem(
                                        value: type,
                                        child: Text(type),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _materialType = value!;
                                      });
                                    },
                                  ),
                                ),

                                const SizedBox(width: 16),

                                // Chapters Field
                                Expanded(
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      labelText: 'Chapters',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(Icons.list),
                                    ),
                                    keyboardType: TextInputType.number,
                                    initialValue: _chapters.toString(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Enter number of chapters';
                                      }
                                      final chapters = int.tryParse(value);
                                      if (chapters == null || chapters < 0) {
                                        return 'Enter a valid number';
                                      }
                                      return null;
                                    },
                                    onSaved: (value) => _chapters = int.parse(value!),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Size Dropdown
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'File Size',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.storage),
                              ),
                              value: _size,
                              items: _sizeOptions.map((size) {
                                return DropdownMenuItem(
                                  value: size,
                                  child: Text(size),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _size = value!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select file size';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 24),

                            // Submit Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _handleSubmit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Confirm Upload',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (_showUploadForm) const SizedBox(height: 24),

                  // Materials List
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'My Materials (${widget.materials.length})',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                          if (widget.materials.isNotEmpty)
                            Text(
                              'Total Downloads: $totalDownloads',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (widget.materials.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.folder_open,
                                size: 60,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No materials uploaded yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Click "Upload New Material" to add your first material',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...widget.materials.map((material) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _getCategoryColor(material.category),
                                  Color.alphaBlend(const Color(0xCC000000), _getCategoryColor(material.category))
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getMaterialIcon(material.type),
                                    color: const Color(0xFF666666),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        material.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[900],
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              material.category,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF666666),
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              material.type,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF666666),
                                              ),
                                            ),
                                          ),
                                          const Text('•', style: TextStyle(color: Color(0xFF666666))),
                                          Text('${material.chapters} ch', style: const TextStyle(color: Color(0xFF666666))),
                                          const Text('•', style: TextStyle(color: Color(0xFF666666))),
                                          Text(material.size, style: const TextStyle(color: Color(0xFF666666))),
                                          const Text('•', style: TextStyle(color: Color(0xFF666666))),
                                          Text('${material.downloads} downloads', style: const TextStyle(color: Color(0xFF666666))),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Uploaded on ${material.formattedDate}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF666666),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Delete Material'),
                                            content: const Text('Are you sure you want to delete this material? This action cannot be undone.'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  widget.onDelete(material.id);
                                                  Navigator.pop(context);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: const Text('Material deleted successfully'),
                                                      backgroundColor: Colors.red,
                                                    ),
                                                  );
                                                },
                                                child: const Text(
                                                  'Delete',
                                                  style: TextStyle(color: Colors.red),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${material.downloads}',
                                      style: const TextStyle(
                                        color: Color(0xFF2563EB),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'downloads',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Upload Statistics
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Statistics',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[900],
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          childAspectRatio: 1.5,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            _buildStatCard(
                              'Total Materials',
                              '${widget.materials.length}',
                              const Color(0xFFEFF6FF),
                              const Color(0xFF2563EB),
                              Icons.folder,
                            ),
                            _buildStatCard(
                              'Total Downloads',
                              '$totalDownloads',
                              const Color(0xFFF0FDF4),
                              const Color(0xFF16A34A),
                              Icons.download,
                            ),
                            _buildStatCard(
                              'Most Popular',
                              mostPopularCategory,
                              const Color(0xFFF5F3FF),
                              const Color(0xFF8B5CF6),
                              Icons.trending_up,
                            ),
                            _buildStatCard(
                              'This Month',
                              '$thisMonthUploads uploads',
                              const Color(0xFFFFF7ED),
                              const Color(0xFFEA580C),
                              Icons.calendar_today,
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
      ),
    );
  }

  // Helper function to get material icon based on type
  IconData _getMaterialIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'zip':
        return Icons.archive;
      default:
        return Icons.insert_drive_file;
    }
  }

  // Helper widget for Stats
  Widget _buildStatCard(String title, String value, Color bgColor, Color valueColor, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bgColor, Color.alphaBlend(const Color(0xCC000000), bgColor)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: valueColor,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Bottom Navigation Builder
  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.dashboard,
            label: 'Dashboard',
            isActive: false,
            onTap: () => widget.onNavigate('home'),
          ),
          _buildNavItem(
            icon: Icons.cloud_upload,
            label: 'Upload',
            isActive: true,
            onTap: () {},
          ),
          _buildNavItem(
            icon: Icons.people,
            label: 'Students',
            isActive: false,
            onTap: () => widget.onNavigate('student-monitoring'),
          ),
          _buildNavItem(
            icon: Icons.person,
            label: 'Profile',
            isActive: false,
            onTap: () => widget.onNavigate('profile'),
          ),
        ],
      ),
    );
  }

  // Navigation Item Helper
  Widget _buildNavItem({
    required IconData icon,
    required String label,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFEFF6FF) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isActive ? const Color(0xFF2563EB) : const Color(0xFF999999),
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF2563EB) : const Color(0xFF666666),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}