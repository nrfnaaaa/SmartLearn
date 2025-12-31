class Lecturer {
  final String id;
  final String name;
  final String email;
  final String department;
  final DateTime joinDate;
  final int materialsCount;
  final int questionsCount;
  final int studentsCount;
  final int totalDownloads;

  Lecturer({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.joinDate,
    this.materialsCount = 0,
    this.questionsCount = 0,
    this.studentsCount = 0,
    this.totalDownloads = 0,
  });

  factory Lecturer.fromFirestore(Map<String, dynamic> data, String id) {
    return Lecturer(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      department: data['department'] ?? 'Computer Science',
      joinDate: data['joinDate'] != null
          ? DateTime.parse(data['joinDate'])
          : DateTime.now(),
      materialsCount: data['materialsCount'] ?? 0,
      questionsCount: data['questionsCount'] ?? 0,
      studentsCount: data['studentsCount'] ?? 0,
      totalDownloads: data['totalDownloads'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'department': department,
      'joinDate': joinDate.toIso8601String(),
      'materialsCount': materialsCount,
      'questionsCount': questionsCount,
      'studentsCount': studentsCount,
      'totalDownloads': totalDownloads,
    };
  }

  // Format join date for display
  String get formattedJoinDate {
    final month = joinDate.month;
    final year = joinDate.year;

    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return '${months[month - 1]} $year';
  }
}