import 'package:flutter/material.dart';
import 'models.dart';

class MaterialUploadPage extends StatefulWidget {
  final List<LearningMaterial> materials;
  final Function(LearningMaterial) onUpload;
  final Function(String) onDelete;
  final VoidCallback onBack;
  final VoidCallback? onLogout;

  MaterialUploadPage({
    required this.materials,
    required this.onUpload,
    required this.onDelete,
    required this.onBack,
    this.onLogout,
  });

  @override
  _MaterialUploadPageState createState() => _MaterialUploadPageState();
}

class _MaterialUploadPageState extends State<MaterialUploadPage> {
  bool _showUploadForm = false;
  final _formKey = GlobalKey<FormState>();
  final _categories = ['Mathematics', 'Computer Science', 'Physics', 'Chemistry', 'Biology', 'English'];

  String _title = '';
  String _category = 'Mathematics';
  String _size = '';
  int _chapters = 0;

  Color _getCategoryColor(String category) {
    final colors = {
      'Mathematics': Color(0xFFEFF6FF),
      'Computer Science': Color(0xFFF5F3FF),
      'Physics': Color(0xFFF0FDF4),
      'Chemistry': Color(0xFFFFF7ED),
      'Biology': Color(0xFFFDF2F8),
      'English': Color(0xFFEEF2FF),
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

      // Reset form
      _formKey.currentState!.reset();
      setState(() {
        _showUploadForm = false;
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
        backgroundColor: Color(0xFF2563EB),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: widget.onBack,
        ),
        title: Text(
          'Upload Materials',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (widget.onLogout != null)
            IconButton(
              icon: Icon(Icons.logout, color: Colors.white),
              onPressed: widget.onLogout,
              tooltip: 'Logout',
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Content
            Padding(
              padding: EdgeInsets.all(24),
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
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF2563EB).withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Upload New Material',
                              style: TextStyle(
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

                  SizedBox(height: 24),

                  // Upload Form
                  if (_showUploadForm)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upload Learning Material',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[900],
                              ),
                            ),
                            SizedBox(height: 16),

                            // Material Title
                            TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Material Title',
                                hintText: 'e.g., Calculus Fundamentals',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.grey[200]!),
                                ),
                                filled: true,
                                fillColor: Colors.grey[50],
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a title';
                                }
                                return null;
                              },
                              onChanged: (value) => setState(() => _title = value),
                            ),

                            SizedBox(height: 16),

                            // Category Dropdown
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.grey[200]!),
                                ),
                                filled: true,
                                fillColor: Colors.grey[50],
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
                            ),

                            SizedBox(height: 16),

                            // File Size and Chapters
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      labelText: 'File Size',
                                      hintText: 'e.g., 2.4 MB',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.grey[200]!),
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey[50],
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter file size';
                                      }
                                      return null;
                                    },
                                    onChanged: (value) => setState(() => _size = value),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      labelText: 'Number of Chapters',
                                      hintText: 'e.g., 8',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.grey[200]!),
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey[50],
                                    ),
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter number of chapters';
                                      }
                                      return null;
                                    },
                                    onChanged: (value) => setState(() => _chapters = int.tryParse(value) ?? 0),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 16),

                            // File Upload
                            Text(
                              'Upload File',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey[300]!,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  Icon(Icons.cloud_upload, size: 48, color: Colors.grey[400]),
                                  SizedBox(height: 12),
                                  Text(
                                    'Click to upload or drag and drop',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'PDF, DOCX, PPTX (max 50MB)',
                                    style: TextStyle(color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 24),

                            // Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _showUploadForm = false;
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 16),
                                      backgroundColor: Colors.grey[100],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _handleSubmit,
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 16),
                                      backgroundColor: Color(0xFF2563EB),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      'Upload Material',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (_showUploadForm) SizedBox(height: 24),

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
                      SizedBox(height: 16),
                      ...widget.materials.map((material) {
                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [_getCategoryColor(material.category), _getCategoryColor(material.category).withOpacity(0.8)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: EdgeInsets.all(20),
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
                                child: Icon(Icons.description, color: Colors.grey[600]),
                              ),
                              SizedBox(width: 16),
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
                                    SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            material.category,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '•',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                        Text(
                                          '${material.chapters} chapters',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                        Text(
                                          '•',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                        Text(
                                          material.size,
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          'Uploaded: ${material.uploadDate}',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                        Text(' • ', style: TextStyle(color: Colors.grey[600])),
                                        Icon(Icons.download, size: 16, color: Colors.grey[600]),
                                        Text(
                                          ' ${material.downloads} downloads',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(Icons.download, color: Colors.grey[600]),
                                  ),
                                  SizedBox(height: 8),
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: IconButton(
                                      icon: Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: Text('Confirm Delete'),
                                            content: Text('Are you sure you want to delete this material?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  widget.onDelete(material.id);
                                                  Navigator.pop(context);
                                                },
                                                child: Text('Delete', style: TextStyle(color: Colors.red)),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Stats
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(20),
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
                        SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          childAspectRatio: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            _buildStatCard(
                              'Total Materials',
                              '${widget.materials.length}',
                              Color(0xFFEFF6FF),
                              Color(0xFF2563EB),
                            ),
                            _buildStatCard(
                              'Total Downloads',
                              '${widget.materials.fold(0, (sum, m) => sum + m.downloads)}',
                              Color(0xFFF0FDF4),
                              Color(0xFF16A34A),
                            ),
                            _buildStatCard(
                              'Most Popular',
                              widget.materials.isNotEmpty
                                  ? widget.materials.reduce((a, b) => a.downloads > b.downloads ? a : b).category
                                  : 'N/A',
                              Color(0xFFF5F3FF),
                              Color(0xFF8B5CF6),
                            ),
                            _buildStatCard(
                              'This Month',
                              '3 uploads',
                              Color(0xFFFFF7ED),
                              Color(0xFFEA580C),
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

  Widget _buildStatCard(String title, String value, Color bgColor, Color valueColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bgColor, bgColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4),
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
    );
  }
}