// lib/lecturer_learning_materials_page.dart
import 'package:flutter/material.dart';
import 'models.dart';

class LecturerLearningMaterialsPage extends StatefulWidget {
  final List<LearningMaterial> materials;
  final Function(LearningMaterial) onUpload;
  final Function(String) onDelete;
  final Function(String) onNavigate; // ADDED: For navigation support
  final VoidCallback onBack;
  final VoidCallback? onLogout;

  const LecturerLearningMaterialsPage({
    super.key,
    required this.materials,
    required this.onUpload,
    required this.onDelete,
    required this.onNavigate, // ADDED
    required this.onBack,
    this.onLogout,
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
  String _size = '';
  int _chapters = 0;

  Color _getCategoryColor(String category) {
    final colors = {
      'Mathematics': const Color(0xFFEFF6FF),
      'Computer Science': const Color(0xFFF5F3FF),
      'Physics': const Color(0xFFF0FDF4),
      'Chemistry': const Color(0xFFFFF7ED),
      'Biology': const Color(0xFFFDF2F8),
      'English': const Color(0xFFEEF2FF),
    };
    return colors[category] ?? Colors.grey[100]!;
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final material = LearningMaterial(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _title,
        category: _category,
        type: 'PDF',
        size: _size,
        chapters: _chapters,
        uploadDate: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
        downloads: 0,
        uploadedBy: 'Dr. Sarah Wong',
      );

      widget.onUpload(material);
      _formKey.currentState!.reset();
      setState(() {
        _showUploadForm = false;
        // Reset local state variables
        _title = '';
        _category = 'Mathematics';
        _size = '';
        _chapters = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
      // ADDED: Bottom Navigation Bar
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
                                _showUploadForm ? Icons.close : Icons.add,
                                color: Colors.white,
                                size: 24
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
                            // Simple placeholder form fields for the example
                            // In real usage, you'd have your TextFormFields here
                            // mapped to _title, _category, etc.
                            const Center(child: Text("Form fields would go here...")),
                            const SizedBox(height: 16),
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
                                child: const Text('Confirm Upload'),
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
                      Text(
                        'Uploaded Materials (${widget.materials.length})',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[900],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...widget.materials.map((material) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [_getCategoryColor(material.category), Color.alphaBlend(const Color(0xCC000000), _getCategoryColor(material.category))],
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
                                child: const Icon(Icons.description, color: Color(0xFF666666)),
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
                                        const Text('•', style: TextStyle(color: Color(0xFF666666))),
                                        Text('${material.chapters} ch', style: const TextStyle(color: Color(0xFF666666))),
                                        const Text('•', style: TextStyle(color: Color(0xFF666666))),
                                        Text(material.size, style: const TextStyle(color: Color(0xFF666666))),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => widget.onDelete(material.id),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Upload Statistics (FIXED OVERFLOW HERE)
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
                          // FIX: Changed from 2.0 to 1.5 to provide more vertical height
                          childAspectRatio: 1.5,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            _buildStatCard(
                              'Total Materials',
                              '${widget.materials.length}',
                              const Color(0xFFEFF6FF),
                              const Color(0xFF2563EB),
                            ),
                            _buildStatCard(
                              'Total Downloads',
                              '${widget.materials.fold(0, (sum, m) => sum + m.downloads)}',
                              const Color(0xFFF0FDF4),
                              const Color(0xFF16A34A),
                            ),
                            _buildStatCard(
                              'Most Popular',
                              widget.materials.isNotEmpty
                                  ? widget.materials.reduce((a, b) => a.downloads > b.downloads ? a : b).category
                                  : 'N/A',
                              const Color(0xFFF5F3FF),
                              const Color(0xFF8B5CF6),
                            ),
                            _buildStatCard(
                              'This Month',
                              '3 uploads',
                              const Color(0xFFFFF7ED),
                              const Color(0xFFEA580C),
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

  // Helper widget for Stats (FIXED INTERNAL LAYOUT)
  Widget _buildStatCard(String title, String value, Color bgColor, Color valueColor) {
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
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Packs content tightly
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ADDED: Bottom Navigation Builder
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
            icon: Icons.analytics,
            label: 'Home',
            isActive: false,
            onTap: () => widget.onNavigate('home'),
          ),
          _buildNavItem(
            icon: Icons.cloud_upload,
            label: 'Upload',
            isActive: true, // Active for this page
            onTap: () {}, // Already here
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

  // ADDED: Navigation Item Helper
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
              color: isActive ? const Color(0xFFEFF6FF) : Colors.grey[100], // Adjusted color to match Blue theme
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