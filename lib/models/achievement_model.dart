/// Achievement model
class AchievementModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String type; // certificate, award, project, activity, other
  final String stage; // primary, intermediate, high_school
  final DateTime date;
  final List<String> imageUrls;
  final List<String> videoUrls;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  AchievementModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.type,
    required this.stage,
    required this.date,
    this.imageUrls = const [],
    this.videoUrls = const [],
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert AchievementModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'type': type,
      'stage': stage,
      'date': date.toIso8601String(),
      'imageUrls': imageUrls,
      'videoUrls': videoUrls,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create AchievementModel from Firestore document
  factory AchievementModel.fromMap(Map<String, dynamic> map) {
    return AchievementModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: map['type'] ?? '',
      stage: map['stage'] ?? '',
      date: DateTime.parse(map['date']),
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      videoUrls: List<String>.from(map['videoUrls'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  /// Create a copy of AchievementModel with updated fields
  AchievementModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? type,
    String? stage,
    DateTime? date,
    List<String>? imageUrls,
    List<String>? videoUrls,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      stage: stage ?? this.stage,
      date: date ?? this.date,
      imageUrls: imageUrls ?? this.imageUrls,
      videoUrls: videoUrls ?? this.videoUrls,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
