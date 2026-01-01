import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class MonitorStudentsPage extends StatelessWidget {
  MonitorStudentsPage({super.key}); // removed const

  final List<String> _topics = ['Physics', 'Math', 'Chemistry', 'Biology'];
  final List<double> _percentages = [75, 82, 60, 90];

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
          colors: [Color(0xFF16A34A), Color(0xFF2563EB)],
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
        Expanded(child: _summaryCard(Icons.people, 'Total Students', '15')),
        const SizedBox(width: 12),
        Expanded(child: _summaryCard(Icons.bar_chart, 'Class Average', '78%')),
        const SizedBox(width: 12),
        Expanded(child: _summaryCard(Icons.quiz, 'Total Quizzes', '120')),
        const SizedBox(width: 12),
        Expanded(child: _summaryCard(Icons.flash_on, 'Active Today', '9')),
      ],
    );
  }

  Widget _summaryCard(IconData icon, String title, String value) {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 12),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.green.withOpacity(0.1),
            child: Icon(icon, size: 20, color: Colors.green),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }

  // ================= Performance Section with Bar Chart =================
  Widget _buildPerformanceSection() {
    return Row(
      children: [
        Expanded(child: _barChartBox()),
        const SizedBox(width: 16),
        Expanded(
          child: _infoBox(
            'Class Performance Trend',
            'Chart goes here',
            isChart: true,
          ),
        ),
      ],
    );
  }

  Widget _barChartBox() {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Performance by Topics', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    // Updated for newer fl_chart versions
                    getTooltipColor: (bar) => Colors.blueGrey,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final topic = _topics[groupIndex];
                      final percentage = _percentages[groupIndex];
                      return BarTooltipItem(
                        '$topic\n${percentage.toStringAsFixed(0)}%',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= _topics.length) return const Text('');
                        return Text(_topics[index], style: const TextStyle(fontSize: 10));
                      },
                      reservedSize: 40,
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(_percentages.length, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: _percentages[index],
                        color: Colors.green,
                        width: 16,
                        borderRadius: BorderRadius.circular(6),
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

  Widget _infoBox(String title, String content, {bool isChart = false}) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: isChart ? const Icon(Icons.show_chart, size: 40) : Text(content),
            ),
          ),
        ],
      ),
    );
  }

  // ================= Search Box =================
  Widget _buildSearchBox() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search student by name...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ================= Student Performance =================
  Widget _buildStudentPerformance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Student Performance (3 students)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _studentCard('John Doe', '2h ago'),
        _studentCard('Jane Smith', '5h ago'),
        _studentCard('Michael Lee', '1d ago'),
      ],
    );
  }

  Widget _studentCard(String name, String lastActive) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 24, child: Icon(Icons.person)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('Last active: $lastActive', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Avg Score: 75%'),
              Text('Quizzes: 8'),
              Text('Time: 12h'),
            ],
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Weak Topics: Physics'),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: null, child: const Text('View Details')),
              ElevatedButton(onPressed: null, child: const Text('Notify')),
            ],
          ),
        ],
      ),
    );
  }

  // ================= Class Insights =================
  Widget _buildClassInsights() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Class Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          ListTile(
            leading: Icon(Icons.trending_up, color: Colors.green),
            title: Text('Strong Performance'),
            subtitle: Text('2 students are performing above 75%'),
          ),
          ListTile(
            leading: Icon(Icons.warning, color: Colors.orange),
            title: Text('Need Support'),
            subtitle: Text('1 student needs additional support'),
          ),
          ListTile(
            leading: Icon(Icons.bar_chart, color: Colors.blue),
            title: Text('Most Common Weak Topics'),
            subtitle: Text('Physics requires more attention – consider adding materials'),
          ),
        ],
      ),
    );
  }
}