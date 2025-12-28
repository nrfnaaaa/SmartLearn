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
}

class User {
  final String name;
  final String email;
  final String role;

  User({
    required this.name,
    required this.email,
    required this.role,
  });
}

class VideoResource {
  final String title;
  final String duration;
  final String views;

  VideoResource({
    required this.title,
    required this.duration,
    required this.views,
  });
}

class AudioLecture {
  final String title;
  final int episodes;
  final String duration;

  AudioLecture({
    required this.title,
    required this.episodes,
    required this.duration,
  });
}