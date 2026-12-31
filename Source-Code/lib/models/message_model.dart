class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        text: json['text'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class ConversationModel {
  const ConversationModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.parentId,
    required this.parentName,
    required this.studentName,
    required this.messages,
    this.unreadForTeacher = 0,
    this.unreadForParent = 0,
  });

  final String id;
  final String teacherId;
  final String teacherName;
  final String parentId;
  final String parentName;
  final String studentName;
  final List<ChatMessage> messages;
  final int unreadForTeacher;
  final int unreadForParent;

  ConversationModel copyWith({
    List<ChatMessage>? messages,
    int? unreadForTeacher,
    int? unreadForParent,
  }) =>
      ConversationModel(
        id: id,
        teacherId: teacherId,
        teacherName: teacherName,
        parentId: parentId,
        parentName: parentName,
        studentName: studentName,
        messages: messages ?? this.messages,
        unreadForTeacher: unreadForTeacher ?? this.unreadForTeacher,
        unreadForParent: unreadForParent ?? this.unreadForParent,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'parentId': parentId,
        'parentName': parentName,
        'studentName': studentName,
        'messages': messages.map((m) => m.toJson()).toList(),
        'unreadForTeacher': unreadForTeacher,
        'unreadForParent': unreadForParent,
      };

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        id: json['id'] as String,
        teacherId: json['teacherId'] as String,
        teacherName: json['teacherName'] as String,
        parentId: json['parentId'] as String,
        parentName: json['parentName'] as String,
        studentName: json['studentName'] as String,
        messages: (json['messages'] as List<dynamic>)
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
        unreadForTeacher: json['unreadForTeacher'] as int? ?? 0,
        unreadForParent: json['unreadForParent'] as int? ?? 0,
      );
}
