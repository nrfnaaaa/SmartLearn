class LearningMaterial {
  final String id;
  final String title;
  final String category;
  final String type;
  final String size;
  final int chapters;
  final String uploadDate;
  final int downloads;
  final String uploadedBy;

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
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'type': type,
      'size': size,
      'chapters': chapters,
      'uploadDate': uploadDate,
      'downloads': downloads,
      'uploadedBy': uploadedBy,
    };
  }

  // Create from Firestore document
  factory LearningMaterial.fromMap(Map<String, dynamic> data, String id) {
    return LearningMaterial(
      id: id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      type: data['type'] ?? '',
      size: data['size'] ?? '',
      chapters: data['chapters'] ?? 0,
      uploadDate: data['uploadDate'] ?? '',
      downloads: data['downloads'] ?? 0,
      uploadedBy: data['uploadedBy'] ?? '',
    );
  }

  // Copy with method for immutability
  LearningMaterial copyWith({
    String? id,
    String? title,
    String? category,
    String? type,
    String? size,
    int? chapters,
    String? uploadDate,
    int? downloads,
    String? uploadedBy,
  }) {
    return LearningMaterial(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      type: type ?? this.type,
      size: size ?? this.size,
      chapters: chapters ?? this.chapters,
      uploadDate: uploadDate ?? this.uploadDate,
      downloads: downloads ?? this.downloads,
      uploadedBy: uploadedBy ?? this.uploadedBy,
    );
  }
}

class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final String role; // Only 'lecturer' or 'student'
  final bool profileComplete;

  AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.profileComplete,
  });

  // Fixed factory constructor
  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'student', // Default to 'student'
      profileComplete: data['profileComplete'] ?? false,
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'role': role,
      'profileComplete': profileComplete,
    };
  }

  // Copy with method for immutability
  AppUser copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? role,
    bool? profileComplete,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      profileComplete: profileComplete ?? this.profileComplete,
    );
  }

  // Check if user is lecturer
  bool get isLecturer => role.toLowerCase() == 'lecturer';

  // Check if user is student
  bool get isStudent => role.toLowerCase() == 'student';

  // Validate role (only lecturer or student allowed)
  static bool isValidRole(String role) {
    final lowerRole = role.toLowerCase();
    return lowerRole == 'lecturer' || lowerRole == 'student';
  }
}

class VideoResource {
  final String id;
  final String title;
  final String duration;
  final String views;
  final String? url; // Optional video URL
  final String? thumbnail; // Optional thumbnail URL
  final String? description; // Optional description
  final String? category; // Optional category
  final DateTime? uploadDate; // Optional upload date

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

  // Convert to Map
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

  // Create from Map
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

  // Copy with method
  VideoResource copyWith({
    String? id,
    String? title,
    String? duration,
    String? views,
    String? url,
    String? thumbnail,
    String? description,
    String? category,
    DateTime? uploadDate,
  }) {
    return VideoResource(
      id: id ?? this.id,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      views: views ?? this.views,
      url: url ?? this.url,
      thumbnail: thumbnail ?? this.thumbnail,
      description: description ?? this.description,
      category: category ?? this.category,
      uploadDate: uploadDate ?? this.uploadDate,
    );
  }
}

class AudioLecture {
  final String id;
  final String title;
  final int episodes;
  final String duration;
  final String? description; // Optional description
  final String? speaker; // Optional speaker name
  final String? coverImage; // Optional cover image URL
  final List<String>? tags; // Optional tags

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

  // Convert to Map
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

  // Create from Map
  factory AudioLecture.fromMap(Map<String, dynamic> data, String id) {
    return AudioLecture(
      id: id,
      title: data['title'] ?? '',
      episodes: data['episodes'] ?? 0,
      duration: data['duration'] ?? '',
      description: data['description'],
      speaker: data['speaker'],
      coverImage: data['coverImage'],
      tags: data['tags'] != null
          ? List<String>.from(data['tags'])
          : null,
    );
  }

  // Copy with method
  AudioLecture copyWith({
    String? id,
    String? title,
    int? episodes,
    String? duration,
    String? description,
    String? speaker,
    String? coverImage,
    List<String>? tags,
  }) {
    return AudioLecture(
      id: id ?? this.id,
      title: title ?? this.title,
      episodes: episodes ?? this.episodes,
      duration: duration ?? this.duration,
      description: description ?? this.description,
      speaker: speaker ?? this.speaker,
      coverImage: coverImage ?? this.coverImage,
      tags: tags ?? this.tags,
    );
  }
}