enum NoticeCategory {
  schoolNotice('School Notice'),
  holiday('Holiday'),
  examination('Examination'),
  event('Event'),
  urgent('Urgent');

  const NoticeCategory(this.label);
  final String label;
}

class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.targetClass,
    required this.publishedAt,
    required this.authorName,
    this.readByUserIds = const [],
  });

  final String id;
  final String title;
  final String body;
  final NoticeCategory category;
  final String targetClass; // 'All Classes' or e.g. 'Grade 8 - A'
  final DateTime publishedAt;
  final String authorName;
  final List<String> readByUserIds;

  bool isReadBy(String userId) => readByUserIds.contains(userId);

  NoticeModel copyWith({List<String>? readByUserIds}) => NoticeModel(
        id: id,
        title: title,
        body: body,
        category: category,
        targetClass: targetClass,
        publishedAt: publishedAt,
        authorName: authorName,
        readByUserIds: readByUserIds ?? this.readByUserIds,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'targetClass': targetClass,
        'publishedAt': publishedAt.toIso8601String(),
        'authorName': authorName,
        'readByUserIds': readByUserIds,
      };

  factory NoticeModel.fromJson(Map<String, dynamic> json) => NoticeModel(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        category: NoticeCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => NoticeCategory.schoolNotice,
        ),
        targetClass: json['targetClass'] as String,
        publishedAt: DateTime.parse(json['publishedAt'] as String),
        authorName: json['authorName'] as String,
        readByUserIds: List<String>.from(json['readByUserIds'] as List? ?? const []),
      );
}
