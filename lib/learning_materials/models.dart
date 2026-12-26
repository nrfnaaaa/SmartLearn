import 'package:cloud_firestore/cloud_firestore.dart';

class LearningMaterial {
  final String id;
  final String title;
  final String category;
  final String type;
  final String size;
  final int chapters;
  final Timestamp uploadDate; // Change from String to Timestamp
  final int downloads;
  final String uploadedBy;
  final String uploadedById; // Add user ID for filtering

  LearningMaterial({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.size,
    required this.chapters,
    required this.uploadDate,
    required this.downloads,
    required this.uploadedBy,
    required this.uploadedById, // Added
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'type': type,
      'size': size,
      'chapters': chapters,
      'uploadDate': uploadDate,
      'downloads': downloads,
      'uploadedBy': uploadedBy,
      'uploadedById': uploadedById, // Added
    };
  }

  //Simulated CR-04:safe defaults for invalid Firestore type
  factory LearningMaterial.fromMap(Map<String, dynamic> data, String id) {
    String text(String key, [String fallback = '']) {
      final value = data[key];
      return value is String ? value : fallback;
    }

    int number(String key) {
      final value = data[key];
      return value is num && value.isFinite ? value.toInt() : 0;
    }

    final date = data['uploadDate'];

    return LearningMaterial(
      id: id,
      title: text('title'),
      category: text('category'),
      type: text('type', 'PDF'),
      size: text('size', '0 MB'),
      chapters: number('chapters'),
      uploadDate: date is Timestamp ? date : Timestamp.now(),
      downloads: number('downloads'),
      uploadedBy: text('uploadedBy'),
      uploadedById: text('uploadedById'),
    );
  }

  String get formattedDate {
    try {
      final date = uploadDate.toDate();
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown date';
    }
  }
}

class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final String role; // "Lecturer" or "Student"
  final bool profileComplete;
  final int materialsCount;
  final int questionsCount;
  final int studentsCount;
  final String? department;

  AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.profileComplete,
    this.materialsCount = 0,
    this.questionsCount = 0,
    this.studentsCount = 0,
    this.department,
  });

  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'student',
      profileComplete:
          data['profileComplete'] ?? false, // Make sure this is included
      materialsCount: data['materialsCount'] ?? 0,
      questionsCount: data['questionsCount'] ?? 0,
      studentsCount: data['studentsCount'] ?? 0,
      department: data['department'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'role': role,
      'profileComplete': profileComplete,
      'materialsCount': materialsCount,
      'questionsCount': questionsCount,
      'studentsCount': studentsCount,
      'department': department,
    };
  }

  // Add copyWith method
  AppUser copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? role,
    bool? profileComplete,
    int? materialsCount,
    int? questionsCount,
    int? studentsCount,
    String? department,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      profileComplete: profileComplete ?? this.profileComplete,
      materialsCount: materialsCount ?? this.materialsCount,
      questionsCount: questionsCount ?? this.questionsCount,
      studentsCount: studentsCount ?? this.studentsCount,
      department: department ?? this.department,
    );
  }

  bool get isLecturer => role.toLowerCase() == 'lecturer';
  bool get isStudent => role.toLowerCase() == 'student';
}

class VideoResource {
  final String id;
  final String title;
  final String duration;
  final String views;
  final String? url;
  final String? thumbnail;
  final String? description;
  final String? category;
  final DateTime? uploadDate;

  VideoResource({
    required this.title,
    required this.duration,
    required this.views,
    this.id = '',
    this.url,
    this.thumbnail,
    this.description,
    this.category,
    this.uploadDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'duration': duration,
      'views': views,
      'url': url,
      'thumbnail': thumbnail,
      'description': description,
      'category': category,
      'uploadDate': uploadDate?.toIso8601String(),
    };
  }

  factory VideoResource.fromMap(Map<String, dynamic> data, String id) {
    return VideoResource(
      id: id,
      title: data['title'] ?? '',
      duration: data['duration'] ?? '',
      views: data['views'] ?? '0',
      url: data['url'],
      thumbnail: data['thumbnail'],
      description: data['description'],
      category: data['category'],
      uploadDate: data['uploadDate'] != null
          ? DateTime.tryParse(data['uploadDate'])
          : null,
    );
  }
}

class AudioLecture {
  final String id;
  final String title;
  final int episodes;
  final String duration;
  final String? description;
  final String? speaker;
  final String? coverImage;
  final List<String>? tags;

  AudioLecture({
    required this.title,
    required this.episodes,
    required this.duration,
    this.id = '',
    this.description,
    this.speaker,
    this.coverImage,
    this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'episodes': episodes,
      'duration': duration,
      'description': description,
      'speaker': speaker,
      'coverImage': coverImage,
      'tags': tags,
    };
  }

  factory AudioLecture.fromMap(Map<String, dynamic> data, String id) {
    return AudioLecture(
      id: id,
      title: data['title'] ?? '',
      episodes: data['episodes'] ?? 0,
      duration: data['duration'] ?? '',
      description: data['description'],
      speaker: data['speaker'],
      coverImage: data['coverImage'],
      tags: data['tags'] != null ? List<String>.from(data['tags']) : null,
    );
  }
}

// In your models.dart file, add:

class Student {
  final String id;
  final String name;
  final String email;
  final String department;
  final DateTime joinDate;
  final String status; // 'Active' or 'Inactive'
  final int avgScore;
  final int quizzesCompleted;
  final String weakTopics; // Comma-separated topics
  final String lastActive; // e.g., '2h ago', '1d ago'
  final String? profileImageUrl;
  final String lecturerId; // ID of the lecturer who owns this student

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.joinDate,
    required this.status,
    required this.avgScore,
    required this.quizzesCompleted,
    required this.weakTopics,
    required this.lastActive,
    this.profileImageUrl,
    required this.lecturerId,
  });

  /// Convert Student object to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'department': department,
      'joinDate': Timestamp.fromDate(joinDate), // Always store as Timestamp
      'status': status,
      'avgScore': avgScore,
      'quizzesCompleted': quizzesCompleted,
      'weakTopics': weakTopics,
      'lastActive': lastActive,
      'profileImageUrl': profileImageUrl,
      'lecturerId': lecturerId,
    };
  }

  /// Create Student object from Firestore map
  factory Student.fromMap(Map<String, dynamic> data, {String? id}) {
    final joinDateField = data['joinDate'];
    DateTime joinDate;

    if (joinDateField is Timestamp) {
      joinDate = joinDateField.toDate();
    } else if (joinDateField is String) {
      joinDate = DateTime.tryParse(joinDateField) ?? DateTime.now();
    } else {
      joinDate = DateTime.now();
    }

    return Student(
      id: id ?? data['id'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      department: data['department'] ?? '',
      joinDate: joinDate,
      status: data['status'] ?? 'Active',
      avgScore: (data['avgScore'] ?? 0).toInt(),
      quizzesCompleted: (data['quizzesCompleted'] ?? 0).toInt(),
      weakTopics: data['weakTopics'] ?? '',
      lastActive: data['lastActive'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      lecturerId: data['lecturerId'] ?? '',
    );
  }

  /// Directly create Student from Firestore DocumentSnapshot
  factory Student.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Student.fromMap(data, id: doc.id);
  }
}
