enum RemarkCategory {
  academic('Academic'),
  performance('Performance'),
  achievement('Achievement'),
  behavioural('Behavioural'),
  improvement('Improvement');

  const RemarkCategory(this.label);
  final String label;
}

class ProgressRemarkModel {
  const ProgressRemarkModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.teacherName,
    required this.subject,
    required this.category,
    required this.note,
    required this.createdAt,
    this.parentReply,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String teacherName;
  final String subject;
  final RemarkCategory category;
  final String note;
  final DateTime createdAt;
  final String? parentReply;

  ProgressRemarkModel copyWith({String? parentReply}) => ProgressRemarkModel(
        id: id,
        studentId: studentId,
        studentName: studentName,
        teacherName: teacherName,
        subject: subject,
        category: category,
        note: note,
        createdAt: createdAt,
        parentReply: parentReply ?? this.parentReply,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'teacherName': teacherName,
        'subject': subject,
        'category': category.name,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
        'parentReply': parentReply,
      };

  factory ProgressRemarkModel.fromJson(Map<String, dynamic> json) =>
      ProgressRemarkModel(
        id: json['id'] as String,
        studentId: json['studentId'] as String,
        studentName: json['studentName'] as String,
        teacherName: json['teacherName'] as String,
        subject: json['subject'] as String,
        category: RemarkCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => RemarkCategory.academic,
        ),
        note: json['note'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        parentReply: json['parentReply'] as String?,
      );
}
