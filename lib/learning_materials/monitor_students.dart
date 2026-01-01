import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class MonitorStudentsPage extends StatefulWidget {
  MonitorStudentsPage({super.key});

  @override
  State<MonitorStudentsPage> createState() => _MonitorStudentsPageState();
}

class _MonitorStudentsPageState extends State<MonitorStudentsPage> {
  final List<String> _topics = ['Physics', 'Math', 'Chemistry', 'Biology'];
  final List<double> _percentages = [75, 82, 60, 90];
  final List<Color> _barColors = [
    Color(0xFF7C3AED), // Purple
    Color(0xFF2563EB), // Blue
    Color(0xFF16A34A), // Green
    Color(0xFFD97706), // Amber
  ];

  // Line chart data for weekly performance
  final List<String> _weeks = ['Week 1', 'Week 2', 'Week 3', 'Week 4', 'Week 5'];
  final List<double> _weeklyScores = [65, 72, 78, 82, 85];
  final List<double> _weeklyQuizzes = [18, 22, 25, 28, 30];

  // Student data
  final List<Map<String, dynamic>> _allStudents = [
    {
      'name': 'Muhammad Haikal bin Hassan',
      'lastActive': '2h ago',
      'avgScore': 75,
      'quizzes': 8,
      'weakTopics': 'Physics',
      'email': 'haikalhasaan@unimas.siswa.my',
      'joinDate': 'Sep 2023',
      'status': 'Active',
    },
    {
      'name': 'Nur Hanirah binti Fuad',
      'lastActive': '5h ago',
      'avgScore': 92,
      'quizzes': 12,
      'weakTopics': 'Math',
      'email': 'hanirahfuad@siswa.unimas.my',
      'joinDate': 'Aug 2023',
      'status': 'Active',
    },
    {
      'name': 'Michael Ang',
      'lastActive': '1d ago',
      'avgScore': 68,
      'quizzes': 6,
      'weakTopics': 'Physics, Chemistry',
      'email': 'michaelang@siswa.unimas.my',
      'joinDate': 'Oct 2023',
      'status': 'Active',
    },
    {
      'name': 'Yanti binti Yanto',
      'lastActive': '3h ago',
      'avgScore': 88,
      'quizzes': 10,
      'weakTopics': 'Biology',
      'email': 'yantiyanto@siswa.unimas.my',
      'joinDate': 'Sep 2023',
      'status': 'Active',
    },
    {
      'name': 'Robert Chen',
      'lastActive': '2d ago',
      'avgScore': 72,
      'quizzes': 9,
      'weakTopics': 'Chemistry',
      'email': 'robert.chen@unimas.siswa.my',
      'joinDate': 'Nov 2023',
      'status': 'Inactive',
    },
    {
      'name': 'Emily Wilson',
      'lastActive': '4h ago',
      'avgScore': 95,
      'quizzes': 15,
      'weakTopics': 'None',
      'email': 'emily.w@unimas.siswa.my',
      'joinDate': 'Jul 2023',
      'status': 'Active',
    },
  ];

  // Search functionality
  String _searchQuery = '';
  List<Map<String, dynamic>> _filteredStudents = [];
  TextEditingController _searchController = TextEditingController();

  // Show all students state
  bool _showAllStudents = false;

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
    _filteredStudents = List.from(_allStudents);
    _searchController.addListener(() {
      if (_searchController.text != _searchQuery) {
        _filterStudents(_searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterStudents(String query) {
    setState(() {
      _searchQuery = query;

      if (query.isEmpty) {
        _filteredStudents = List.from(_allStudents);
      } else {
        final lowerCaseQuery = query.toLowerCase();
        _filteredStudents = _allStudents.where((student) {
          final name = student['name'].toString().toLowerCase();
          final email = student['email'].toString().toLowerCase();
          return name.contains(lowerCaseQuery) || email.contains(lowerCaseQuery);
        }).toList();

        // Sort: exact matches first, then partial matches
        _filteredStudents.sort((a, b) {
          final aName = a['name'].toString().toLowerCase();
          final bName = b['name'].toString().toLowerCase();

          // Check for exact name match
          final aExactMatch = aName == lowerCaseQuery;
          final bExactMatch = bName == lowerCaseQuery;

          if (aExactMatch && !bExactMatch) return -1;
          if (!aExactMatch && bExactMatch) return 1;

          // Check for starts with match
          final aStartsWith = aName.startsWith(lowerCaseQuery);
          final bStartsWith = bName.startsWith(lowerCaseQuery);

          if (aStartsWith && !bStartsWith) return -1;
          if (!aStartsWith && bStartsWith) return 1;

          // Check for contains match position
          final aIndex = aName.indexOf(lowerCaseQuery);
          final bIndex = bName.indexOf(lowerCaseQuery);

          if (aIndex < bIndex) return -1;
          if (aIndex > bIndex) return 1;

          // Alphabetical order as tiebreaker
          return aName.compareTo(bName);
        });
      }

      // When searching, always show all search results
      if (query.isNotEmpty) {
        _showAllStudents = true;
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _filterStudents('');
    setState(() {
      _showAllStudents = false;
    });
  }

  void _toggleShowAllStudents() {
    setState(() {
      _showAllStudents = !_showAllStudents;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildSummaryCards(),
                    const SizedBox(height: 20),
                    _buildPerformanceSection(),
                    const SizedBox(height: 20),
                    _buildSearchBox(),
                    const SizedBox(height: 20),
                    _buildStudentPerformance(),
                    const SizedBox(height: 20),
                    _buildClassInsights(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= Header with Back Button =================
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Student Monitoring',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Track performance and identify areas for support',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= Summary Cards (Horizontal) =================
  Widget _buildSummaryCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.people,
            title: 'Total Students',
            value: _allStudents.length.toString(),
            cardColor: Color(0xFF2563EB), // Blue
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard(
            icon: Icons.bar_chart,
            title: 'Class Average',
            value: '78%',
            cardColor: Color(0xFF16A34A), // Green
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard(
            icon: Icons.quiz,
            title: 'Total Quizzes',
            value: '120',
            cardColor: Color(0xFF7C3AED), // Purple
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard(
            icon: Icons.flash_on,
            title: 'Active Today',
            value: '9',
            cardColor: Color(0xFFD97706), // Orange
            iconColor: Colors.white,
            textColor: Colors.white,
            valueColor: Colors.white,
          ),
        ),
      ],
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
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 12),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.2), // Light white overlay
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                    fontSize: 16,
                    color: valueColor,
                    fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= Performance Section with Bar Chart =================
  Widget _buildPerformanceSection() {
    return Container(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _barChartBox()),
              const SizedBox(width: 16),
              Expanded(child: _lineChartBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barChartBox() {
    return Container(
      height: 240,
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
          const Text(
            'Performance by Topics',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Current week scores',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceBetween,
                maxY: 100,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (bar) => Colors.blueGrey,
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
                      reservedSize: 28,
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
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                      reservedSize: 32,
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
                groupsSpace: 12,
                barGroups: List.generate(_percentages.length, (index) {
                  return BarChartGroupData(
                    x: index,
                    barsSpace: 0,
                    barRods: [
                      BarChartRodData(
                        toY: _percentages[index],
                        color: _barColors[index],
                        width: 28,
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
      height: 240,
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
          const Text(
            'Class Performance Trend',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Weekly progress over 5 weeks',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) => Colors.blueGrey,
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
                      reservedSize: 28,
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
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                      reservedSize: 28,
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
                          radius: 4,
                          color: Color(0xFF7C3AED),
                          strokeWidth: 2,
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
                          radius: 3,
                          color: Color(0xFF16A34A),
                          strokeWidth: 2,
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  // ================= Student Performance =================
  Widget _buildStudentPerformance() {
    // Get the students to display based on current state
    List<Map<String, dynamic>> studentsToShow;

    if (_searchQuery.isNotEmpty) {
      // When searching, show all filtered results
      studentsToShow = _filteredStudents;
    } else {
      // When not searching, show either first 3 or all based on _showAllStudents
      studentsToShow = _showAllStudents
          ? _filteredStudents
          : _filteredStudents.take(3).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Student Performance',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_filteredStudents.length} student${_filteredStudents.length != 1 ? 's' : ''} found${!_showAllStudents && _filteredStudents.length > 3 && _searchQuery.isEmpty ? ' (showing 3)' : ''}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (_searchQuery.isNotEmpty)
              Chip(
                label: Text('Search: "$_searchQuery"'),
                backgroundColor: Color(0xFFF5F3FF),
                onDeleted: _clearSearch,
              ),
          ],
        ),
        const SizedBox(height: 16),

        if (_filteredStudents.isEmpty)
          _buildNoResults(),
        if (_filteredStudents.isNotEmpty)
          ...studentsToShow.asMap().entries.map((entry) {
            final index = entry.key;
            final student = entry.value;
            return _studentCard(
              student['name'],
              student['lastActive'],
              student['avgScore'],
              student['quizzes'],
              student['weakTopics'],
              student['email'],
              student['joinDate'],
              student['status'],
              isSearchMatch: _searchQuery.isNotEmpty &&
                  student['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()),
              cardColor: _studentCardColors[index % _studentCardColors.length], // Cycle through colors
            );
          }),

        // Show "See All" or "See Less" button when there are more than 3 students and not searching
        if (_filteredStudents.length > 3 && _searchQuery.isEmpty)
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
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  side: BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _showAllStudents ? 'See Less' : 'See All (${_filteredStudents.length})',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _showAllStudents ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNoResults() {
    return Container(
      padding: const EdgeInsets.all(32),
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
          Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No students found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching with a different name or email',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _clearSearch,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              side: BorderSide(color: Color(0xFF7C3AED)),
            ),
            child: Text(
              'Clear Search',
              style: TextStyle(color: Color(0xFF7C3AED)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentCard(
      String name,
      String lastActive,
      int avgScore,
      int quizzes,
      String weakTopics,
      String email,
      String joinDate,
      String status, {
        bool isSearchMatch = false,
        Color? cardColor,
      }) {
    // Calculate total time (quizzes * 1.5 hours per quiz)
    final totalTime = quizzes * 1.5;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor ?? (isSearchMatch ? Color(0xFFF5F3FF) : Colors.white),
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
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Color(0xFFF5F3FF),
                child: Text(
                  name.substring(0, 1),
                  style: TextStyle(
                    color: Color(0xFF7C3AED),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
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
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isSearchMatch ? Color(0xFF7C3AED) : Colors.black,
                            ),
                          ),
                        ),
                        if (isSearchMatch)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Color(0xFF7C3AED),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'MATCH',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      email,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Joined $joinDate',
                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: status == 'Active' ? Colors.green[50] : Colors.orange[50],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: status == 'Active' ? Colors.green[700] : Colors.orange[700],
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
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
          const SizedBox(height: 16),

          // Horizontal Metrics Section (WHITE BOXES)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Avg Score
              Expanded(
                child: _simpleMetricBox(
                  title: 'Avg Score',
                  value: '$avgScore%',
                  icon: Icons.bar_chart,
                  score: avgScore,
                ),
              ),
              const SizedBox(width: 8),

              // Quizzes
              Expanded(
                child: _simpleMetricBox(
                  title: 'Quizzes',
                  value: '$quizzes',
                  icon: Icons.quiz,
                  score: quizzes,
                ),
              ),
              const SizedBox(width: 8),

              // Total Time
              Expanded(
                child: _simpleMetricBox(
                  title: 'Total Time',
                  value: '${totalTime}h',
                  icon: Icons.timer,
                  score: totalTime.toInt(),
                ),
              ),
              const SizedBox(width: 8),

              // Weak Topics
              Expanded(
                child: _simpleMetricBox(
                  title: 'Weak Topics',
                  value: weakTopics == 'None' ? '0' : weakTopics.split(', ').length.toString(),
                  icon: weakTopics == 'None' ? Icons.star : Icons.warning,
                  score: weakTopics == 'None' ? 100 : 0,
                  isWeakTopics: true,
                  weakTopicsList: weakTopics,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Buttons Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // View Details action
                    print('View details for $name');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // WHITE BACKGROUND
                    foregroundColor: Color(0xFF7C3AED), // Purple text and icon
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Color(0xFF7C3AED), width: 1.5), // Purple border
                    elevation: 0, // No shadow
                  ),
                  icon: Icon(Icons.visibility, size: 18),
                  label: Text(
                    'View Details',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Notify action
                    print('Notify $name');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF7C3AED), // Purple background
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: Icon(Icons.notifications, size: 18, color: Colors.white),
                  label: const Text(
                    'Notify',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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
  Widget _simpleMetricBox({
    required String title,
    required String value,
    required IconData icon,
    required int score,
    bool isWeakTopics = false,
    String weakTopicsList = '',
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white, // WHITE BACKGROUND
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1), // Light grey border
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (isWeakTopics && weakTopicsList != 'None' && weakTopicsList.isNotEmpty)
            Column(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  weakTopicsList,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                    overflow: TextOverflow.ellipsis,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ],
            )
          else
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(height: 4),
          if (isWeakTopics)
            Text(
              weakTopicsList == 'None' ? 'Excellent' : 'Needs help',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            )
          else if (title == 'Avg Score')
            Text(
              _getScoreStatus(score),
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          const Text(
            'Class Insights',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _insightItem(
            Icons.trending_up,
            'Strong Performance',
            'Average score increased by 20% over 5 weeks',
            Color(0xFF16A34A),
            Color(0xFFDCFCE7),
          ),
          const SizedBox(height: 12),
          _insightItem(
            Icons.warning,
            'Need Support',
            '${_allStudents.where((s) => s['avgScore'] < 70).length} student${_allStudents.where((s) => s['avgScore'] < 70).length != 1 ? 's' : ''} need${_allStudents.where((s) => s['avgScore'] < 70).length == 1 ? 's' : ''} additional support',
            Color(0xFFD97706),
            Color(0xFFFEF3C7),
          ),
          const SizedBox(height: 12),
          _insightItem(
            Icons.bar_chart,
            'Most Common Weak Topics',
            'Physics requires more attention – consider adding materials',
            Color(0xFF7C3AED),
            Color(0xFFF5F3FF),
          ),
        ],
      ),
    );
  }

  Widget _insightItem(IconData icon, String title, String subtitle, Color iconColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}