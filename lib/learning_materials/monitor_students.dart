import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:se_lab_project/services/student_service.dart';
import 'package:se_lab_project/learning_materials/models.dart';

class MonitorStudentsPage extends StatefulWidget {
  final String lecturerId;

  const MonitorStudentsPage({
    super.key,
    required this.lecturerId,
  });

  @override
  State<MonitorStudentsPage> createState() => _MonitorStudentsPageState();
}

class _MonitorStudentsPageState extends State<MonitorStudentsPage> {
  final StudentService _studentService = StudentService();
  final List<String> _topics = ['Physics', 'Math', 'Chem', 'Bio'];
  final List<double> _percentages = [75, 82, 60, 90];
  final List<Color> _barColors = [
    Color(0xFF7C3AED), // Purple
    Color(0xFF2563EB), // Blue
    Color(0xFF16A34A), // Green
    Color(0xFFD97706), // Amber
  ];

  final List<String> _weeks = ['W1', 'W2', 'W3', 'W4', 'W5'];
  final List<double> _weeklyScores = [65, 72, 78, 82, 85];
  final List<double> _weeklyQuizzes = [18, 22, 25, 28, 30];

  TextEditingController _searchController = TextEditingController();
  bool _showAllStudents = false;
  String _searchQuery = '';

  // Class statistics
  Map<String, dynamic> _classStats = {
    'totalStudents': 0,
    'classAverage': 0,
    'totalQuizzes': 0,
    'activeToday': 0,
  };

  // List of colors for student cards (will cycle through these)
  final List<Color> _studentCardColors = [
    Color(0xFFE3F2FD), // Light Blue
    Color(0xFFF3E5F5), // Light Purple
    Color(0xFFE8F5E8), // Light Green
    Color(0xFFFFF3E0), // Light Orange
    Color(0xFFFCE4EC), // Light Pink
    Color(0xFFF1F8E9), // Light Lime
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (_searchController.text != _searchQuery) {
        setState(() {
          _searchQuery = _searchController.text;
        });
      }
    });

    // Load class statistics
    _loadClassStatistics();
  }

  Future<void> _loadClassStatistics() async {
    final stats = await _studentService.getClassStatistics(widget.lecturerId);
    setState(() {
      _classStats = stats;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _showAllStudents = false;
    });
  }

  void _toggleShowAllStudents() {
    setState(() {
      _showAllStudents = !_showAllStudents;
    });
  }

  // Method to delete a student
  Future<void> _deleteStudent(String studentId, String studentName) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete $studentName? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _studentService.deleteStudent(studentId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$studentName has been deleted'),
            backgroundColor: Colors.green,
          ),
        );
        // Refresh statistics
        await _loadClassStatistics();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete student: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Method to update student score
  Future<void> _updateStudentScore(Student student) async {
    final scoreController = TextEditingController(text: student.avgScore.toString());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Average Score'),
        content: TextField(
          controller: scoreController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'New Average Score (0-100)',
            hintText: 'Enter score',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final score = int.tryParse(scoreController.text) ?? 0;
              if (score >= 0 && score <= 100) {
                try {
                  await _studentService.updateStudentScore(
                    student.id,
                    score,
                    student.quizzesCompleted,
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Score updated to $score%'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  await _loadClassStatistics(); // Refresh stats
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update score: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please enter a valid score between 0-100'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // Method to toggle student status
  Future<void> _toggleStudentStatus(Student student) async {
    try {
      await _studentService.toggleStudentStatus(student.id, student.status);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${student.name} is now ${student.status == 'Active' ? 'Inactive' : 'Active'}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Method to update weak topics
  Future<void> _updateWeakTopics(Student student) async {
    final topicsController = TextEditingController(text: student.weakTopics);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Weak Topics'),
        content: TextField(
          controller: topicsController,
          decoration: InputDecoration(
            labelText: 'Weak Topics (comma separated)',
            hintText: 'Physics, Math, Chemistry',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final topics = topicsController.text.trim();
              try {
                await _studentService.updateWeakTopics(student.id, topics);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Weak topics updated'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to update topics: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // Add Student Dialog
  Future<void> _showAddStudentDialog() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final departmentController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Student'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter student name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'student@unimas.siswa.my',
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: departmentController,
                decoration: InputDecoration(
                  labelText: 'Department',
                  hintText: 'Computer Science',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && emailController.text.isNotEmpty) {
                final newStudent = Student(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  email: emailController.text,
                  department: departmentController.text,
                  joinDate: DateTime.now(),
                  status: 'Active',
                  avgScore: 0,
                  quizzesCompleted: 0,
                  weakTopics: 'None',
                  lastActive: 'Just now',
                  lecturerId: widget.lecturerId,
                );

                try {
                  await _studentService.addStudent(newStudent);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${nameController.text} added successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  await _loadClassStatistics(); // Refresh stats
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add student: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please fill in all required fields'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildSummaryCards(),
                      const SizedBox(height: 16),
                      _buildPerformanceSection(),
                      const SizedBox(height: 16),
                      _buildSearchBox(),
                      const SizedBox(height: 16),
                      _buildStudentPerformanceSection(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddStudentDialog(),
        backgroundColor: Color(0xFF7C3AED),
        child: Icon(Icons.person_add, color: Colors.white),
        tooltip: 'Add New Student',
      ),
    );
  }

  // ================= Header with Back Button =================
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button and title row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student Monitoring',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track performance and identify areas for support',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= Summary Cards (Horizontal) =================
  Widget _buildSummaryCards() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          const SizedBox(width: 2),
          _summaryCard(
            icon: Icons.people,
            title: 'Total\nStudents',
            value: _classStats['totalStudents'].toString(),
            cardColor: Color(0xFF2563EB), // Blue
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
          const SizedBox(width: 10),
          _summaryCard(
            icon: Icons.bar_chart,
            title: 'Class\nAverage',
            value: '${_classStats['classAverage']}%',
            cardColor: Color(0xFF16A34A), // Green
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
          const SizedBox(width: 10),
          _summaryCard(
            icon: Icons.quiz,
            title: 'Total\nQuizzes',
            value: _classStats['totalQuizzes'].toString(),
            cardColor: Color(0xFF7C3AED), // Purple
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
          const SizedBox(width: 10),
          _summaryCard(
            icon: Icons.flash_on,
            title: 'Active\nToday',
            value: _classStats['activeToday'].toString(),
            cardColor: Color(0xFFD97706), // Orange
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color cardColor,
    required Color iconColor,
    required Color textColor,
    required Color valueColor,
  }) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor, // Full background color
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.3), // Use card color for shadow
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white.withOpacity(0.2), // Light white overlay
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: textColor,
                    height: 1.2,
                  ),
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ================= Performance Section with Bar Chart =================
  Widget _buildPerformanceSection() {
    return Column(
      children: [
        // Bar Chart
        _barChartBox(),
        const SizedBox(height: 12),
        // Line Chart
        _lineChartBox(),
      ],
    );
  }

  Widget _barChartBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance by Topics',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[900]),
          ),
          const SizedBox(height: 4),
          Text(
            'Current week scores',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceBetween,
                maxY: 100,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: Colors.blueGrey,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final topic = _topics[groupIndex];
                      final percentage = _percentages[groupIndex];
                      return BarTooltipItem(
                        '$topic\n${percentage.toStringAsFixed(0)}%',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      interval: 20,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            '${value.toInt()}%',
                            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= _topics.length) return const Text('');
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _topics[index],
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                      reservedSize: 25,
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.grey[300]!, width: 1),
                ),
                gridData: FlGridData(
                  show: true,
                  drawHorizontalLine: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[200]!,
                      strokeWidth: 0.5,
                    );
                  },
                ),
                groupsSpace: 10,
                barGroups: List.generate(_percentages.length, (index) {
                  return BarChartGroupData(
                    x: index,
                    barsSpace: 0,
                    barRods: [
                      BarChartRodData(
                        toY: _percentages[index],
                        color: _barColors[index],
                        width: 22,
                        borderRadius: BorderRadius.circular(2),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 100,
                          color: Colors.grey[100]!,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lineChartBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Class Performance Trend',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[900]),
          ),
          const SizedBox(height: 4),
          Text(
            'Weekly progress over 5 weeks',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: Colors.blueGrey,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((touchedSpot) {
                        final weekIndex = touchedSpot.spotIndex;
                        final week = _weeks[weekIndex];
                        final score = _weeklyScores[weekIndex];
                        return LineTooltipItem(
                          '$week\nScore: ${score.toStringAsFixed(0)}%\nQuizzes: ${_weeklyQuizzes[weekIndex].toInt()}',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawHorizontalLine: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[200]!,
                      strokeWidth: 0.5,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      interval: 20,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            '${value.toInt()}%',
                            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= _weeks.length) return const Text('');
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _weeks[index],
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                      reservedSize: 25,
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.grey[300]!, width: 1),
                ),
                lineBarsData: [
                  // Average Score Line
                  LineChartBarData(
                    spots: List.generate(_weeks.length, (index) {
                      return FlSpot(index.toDouble(), _weeklyScores[index]);
                    }),
                    isCurved: true,
                    color: Color(0xFF7C3AED),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: Color(0xFF7C3AED),
                          strokeWidth: 1.5,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Color(0xFF7C3AED).withOpacity(0.1),
                    ),
                  ),
                  // Quiz Count Line (Secondary axis, scaled to 0-40 range)
                  LineChartBarData(
                    spots: List.generate(_weeks.length, (index) {
                      // Scale quiz count to fit on same chart (0-40 range)
                      final quizScaled = (_weeklyQuizzes[index] / 30) * 40;
                      return FlSpot(index.toDouble(), quizScaled);
                    }),
                    isCurved: true,
                    color: Color(0xFF16A34A),
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 2.5,
                          color: Color(0xFF16A34A),
                          strokeWidth: 1.5,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _lineChartLegendItem(Color(0xFF7C3AED), 'Average Score'),
              const SizedBox(width: 16),
              _lineChartLegendItem(Color(0xFF16A34A), 'Quiz Count'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lineChartLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // ================= Search Box =================
  Widget _buildSearchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search student by name or email...',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear, color: Colors.grey),
            onPressed: _clearSearch,
            tooltip: 'Clear search',
          )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // ================= Student Performance =================
  Widget _buildStudentPerformanceSection() {
    return StreamBuilder<List<Student>>(
      stream: _searchQuery.isEmpty
          ? _studentService.getStudentsByLecturer(widget.lecturerId)
          : _studentService.searchStudents(_searchQuery, widget.lecturerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final students = snapshot.data ?? [];

        return _buildStudentList(students);
      },
    );
  }

  Widget _buildStudentList(List<Student> students) {
    // Determine which students to show based on search and showAll state
    List<Student> studentsToShow;

    if (_searchQuery.isNotEmpty) {
      studentsToShow = students;
    } else {
      studentsToShow = _showAllStudents ? students : students.take(3).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student Performance',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[900]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${students.length} student${students.length != 1 ? 's' : ''} found${!_showAllStudents && students.length > 3 && _searchQuery.isEmpty ? ' (showing 3)' : ''}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              if (_searchQuery.isNotEmpty)
                Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.4),
                  child: Chip(
                    label: Text(
                      'Search: "$_searchQuery"',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    backgroundColor: Color(0xFFF5F3FF),
                    onDeleted: _clearSearch,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (students.isEmpty)
          _buildNoStudents(),

        if (students.isNotEmpty)
          Column(
            children: studentsToShow.asMap().entries.map((entry) {
              final index = entry.key;
              final student = entry.value;
              return _studentCard(
                student,
                index: index,
              );
            }).toList(),
          ),

        // Show "See All" or "See Less" button when there are more than 3 students and not searching
        if (students.length > 3 && _searchQuery.isEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            child: Center(
              child: ElevatedButton(
                onPressed: _toggleShowAllStudents,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  side: BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _showAllStudents ? 'See Less' : 'See All (${students.length})',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _showAllStudents ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNoStudents() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.people, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No students found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Add your first student using the + button'
                : 'Try searching with a different name or email',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (_searchQuery.isNotEmpty)
            OutlinedButton(
              onPressed: _clearSearch,
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                side: BorderSide(color: Color(0xFF7C3AED)),
              ),
              child: Text(
                'Clear Search',
                style: TextStyle(color: Color(0xFF7C3AED), fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _studentCard(Student student, {int index = 0}) {
    final isSearchMatch = _searchQuery.isNotEmpty &&
        (student.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            student.email.toLowerCase().contains(_searchQuery.toLowerCase()));

    final cardColor = _studentCardColors[index % _studentCardColors.length];
    final totalTime = student.quizzesCompleted * 1.5;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: isSearchMatch ? Border.all(color: Color(0xFF7C3AED), width: 1.5) : null,
      ),
      child: Column(
        children: [
          // Student Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFF5F3FF),
                child: Text(
                  student.name.substring(0, 1),
                  style: TextStyle(
                    color: Color(0xFF7C3AED),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            student.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isSearchMatch ? Color(0xFF7C3AED) : Colors.grey[900],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red, size: 18),
                          onPressed: () => _deleteStudent(student.id, student.name),
                          tooltip: 'Delete Student',
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(minWidth: 36, minHeight: 36),
                        ),
                      ],
                    ),
                    Text(
                      student.email,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Joined ${student.joinDate.year}-${student.joinDate.month.toString().padLeft(2, '0')}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                        ),
                        GestureDetector(
                          onTap: () => _toggleStudentStatus(student),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: student.status == 'Active' ? Colors.green[50] : Colors.orange[50],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              student.status,
                              style: TextStyle(
                                color: student.status == 'Active' ? Colors.green[700] : Colors.orange[700],
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal Metrics Section (WHITE BOXES)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Avg Score (clickable to update)
                GestureDetector(
                  onTap: () => _updateStudentScore(student),
                  child: _simpleMetricBox(
                    title: 'Avg Score',
                    value: '${student.avgScore}%',
                    icon: Icons.bar_chart,
                    score: student.avgScore,
                  ),
                ),
                const SizedBox(width: 8),

                // Quizzes
                _simpleMetricBox(
                  title: 'Quizzes',
                  value: '${student.quizzesCompleted}',
                  icon: Icons.quiz,
                  score: student.quizzesCompleted,
                ),
                const SizedBox(width: 8),

                // Total Time
                _simpleMetricBox(
                  title: 'Total Time',
                  value: '${totalTime.toStringAsFixed(1)}h',
                  icon: Icons.timer,
                  score: totalTime.toInt(),
                ),
                const SizedBox(width: 8),

                // Weak Topics (clickable to update)
                GestureDetector(
                  onTap: () => _updateWeakTopics(student),
                  child: _simpleMetricBox(
                    title: 'Weak Topics',
                    value: student.weakTopics == 'None' ? '0' : student.weakTopics.split(', ').length.toString(),
                    icon: student.weakTopics == 'None' ? Icons.star : Icons.warning,
                    score: student.weakTopics == 'None' ? 100 : 0,
                    isWeakTopics: true,
                    weakTopicsList: student.weakTopics,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Buttons Section
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _updateStudentScore(student),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    side: BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.edit, size: 16),
                  label: Text(
                    'Edit Score',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _toggleStudentStatus(student),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: student.status == 'Active' ? Colors.orange : Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: Icon(
                    student.status == 'Active' ? Icons.pause : Icons.play_arrow,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    student.status == 'Active' ? 'Deactivate' : 'Activate',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper method to create simple metric boxes (WHITE BOXES)
  // Alternative: Reduce metric box width to 80px
  Widget _simpleMetricBox({
    required String title,
    required String value,
    required IconData icon,
    required int score,
    bool isWeakTopics = false,
    String weakTopicsList = '',
  }) {
    return Container(
      width: 80, // Reduced from 85
      padding: const EdgeInsets.all(8), // Reduced padding
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon only for mobile, no title text
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(height: 4),

          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (isWeakTopics)
            Column(
              children: [
                const SizedBox(height: 2),
                Text(
                  'Weak',
                  style: TextStyle(
                    fontSize: 8,
                    color: Colors.grey[500],
                  ),
                  maxLines: 1,
                ),
              ],
            )
          else if (title == 'Avg Score')
            Column(
              children: [
                const SizedBox(height: 2),
                Text(
                  _getScoreStatus(score),
                  style: TextStyle(
                    fontSize: 8,
                    color: Colors.grey[500],
                  ),
                  maxLines: 1,
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Helper method to get status text based on score
  String _getScoreStatus(int score) {
    if (score >= 90) return 'Excellent';
    if (score >= 80) return 'Good';
    if (score >= 70) return 'Average';
    return 'Needs Improvement';
  }

  // ================= Class Insights =================
  Widget _buildClassInsights() {
    return StreamBuilder<List<Student>>(
      stream: _studentService.getStudentsByLecturer(widget.lecturerId),
      builder: (context, snapshot) {
        int studentsNeedingHelp = 0;
        String mostCommonWeakTopic = 'N/A';

        if (snapshot.hasData) {
          final students = snapshot.data!;
          studentsNeedingHelp = students.where((s) => s.avgScore < 70).length;

          // Find most common weak topic
          final topicCounts = <String, int>{};
          for (var student in students) {
            if (student.weakTopics != 'None') {
              final topics = student.weakTopics.split(', ');
              for (var topic in topics) {
                final trimmedTopic = topic.trim();
                if (trimmedTopic.isNotEmpty) {
                  topicCounts[trimmedTopic] = (topicCounts[trimmedTopic] ?? 0) + 1;
                }
              }
            }
          }

          if (topicCounts.isNotEmpty) {
            mostCommonWeakTopic = topicCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
          }
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Class Insights',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[900]),
              ),
              const SizedBox(height: 12),
              _insightItem(
                Icons.trending_up,
                'Strong Performance',
                'Average score increased by 20% over 5 weeks',
                Color(0xFF16A34A),
                Color(0xFFDCFCE7),
              ),
              const SizedBox(height: 8),
              _insightItem(
                Icons.warning,
                'Need Support',
                '$studentsNeedingHelp student${studentsNeedingHelp != 1 ? 's' : ''} need${studentsNeedingHelp == 1 ? 's' : ''} additional support',
                Color(0xFFD97706),
                Color(0xFFFEF3C7),
              ),
              const SizedBox(height: 8),
              _insightItem(
                Icons.bar_chart,
                'Most Common Weak Topics',
                '$mostCommonWeakTopic requires more attention – consider adding materials',
                Color(0xFF7C3AED),
                Color(0xFFF5F3FF),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _insightItem(IconData icon, String title, String subtitle, Color iconColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}