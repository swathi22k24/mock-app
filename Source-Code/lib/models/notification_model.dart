import '../core/enums.dart';

enum NotificationType {
  homework('Homework'),
  notice('School Notices'),
  attendance('Attendance'),
  remark('Progress Remarks'),
  message('Messages'),
  meeting('Meeting Requests');

  const NotificationType(this.label);
  final String label;
}

class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.targetUserId,
    required this.targetRole,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String targetUserId;
  final UserRole targetRole;
  final DateTime timestamp;
  final bool isRead;

  AppNotificationModel copyWith({bool? isRead}) => AppNotificationModel(
        id: id,
        type: type,
        title: title,
        body: body,
        targetUserId: targetUserId,
        targetRole: targetRole,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'body': body,
        'targetUserId': targetUserId,
        'targetRole': targetRole.name,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) =>
      AppNotificationModel(
        id: json['id'] as String,
        type: NotificationType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => NotificationType.notice,
        ),
        title: json['title'] as String,
        body: json['body'] as String,
        targetUserId: json['targetUserId'] as String,
        targetRole: UserRole.values.firstWhere(
          (r) => r.name == json['targetRole'],
          orElse: () => UserRole.parent,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
        isRead: json['isRead'] as bool? ?? false,
      );
}
