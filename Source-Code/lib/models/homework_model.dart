class HomeworkModel {
  const HomeworkModel({
    required this.id,
    required this.subject,
    required this.title,
    required this.description,
    required this.className,
    this.selectedStudentIds = const [],
    required this.assignedDate,
    required this.dueDate,
    this.attachments = const [],
    this.isPublished = true,
    this.teacherName = 'Ms. Priya Sharma',
    this.acknowledgedByParentIds = const [],
    this.parentQuestions = const [],
  });

  final String id;
  final String subject;
  final String title;
  final String description;
  final String className;
  final List<String> selectedStudentIds; // Empty = all students in class
  final DateTime assignedDate;
  final DateTime dueDate;
  final List<String> attachments;
  final bool isPublished;
  final String teacherName;
  final List<String> acknowledgedByParentIds;
  final List<String> parentQuestions;

  HomeworkModel copyWith({
    String? subject,
    String? title,
    String? description,
    String? className,
    List<String>? selectedStudentIds,
    DateTime? assignedDate,
    DateTime? dueDate,
    List<String>? attachments,
    bool? isPublished,
    String? teacherName,
    List<String>? acknowledgedByParentIds,
    List<String>? parentQuestions,
  }) {
    return HomeworkModel(
      id: id,
      subject: subject ?? this.subject,
      title: title ?? this.title,
      description: description ?? this.description,
      className: className ?? this.className,
      selectedStudentIds: selectedStudentIds ?? this.selectedStudentIds,
      assignedDate: assignedDate ?? this.assignedDate,
      dueDate: dueDate ?? this.dueDate,
      attachments: attachments ?? this.attachments,
      isPublished: isPublished ?? this.isPublished,
      teacherName: teacherName ?? this.teacherName,
      acknowledgedByParentIds: acknowledgedByParentIds ?? this.acknowledgedByParentIds,
      parentQuestions: parentQuestions ?? this.parentQuestions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'title': title,
        'description': description,
        'className': className,
        'selectedStudentIds': selectedStudentIds,
        'assignedDate': assignedDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'attachments': attachments,
        'isPublished': isPublished,
        'teacherName': teacherName,
        'acknowledgedByParentIds': acknowledgedByParentIds,
        'parentQuestions': parentQuestions,
      };

  factory HomeworkModel.fromJson(Map<String, dynamic> json) => HomeworkModel(
        id: json['id'] as String,
        subject: json['subject'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        className: json['className'] as String,
        selectedStudentIds: List<String>.from(json['selectedStudentIds'] as List? ?? const []),
        assignedDate: DateTime.parse(json['assignedDate'] as String),
        dueDate: DateTime.parse(json['dueDate'] as String),
        attachments: List<String>.from(json['attachments'] as List? ?? const []),
        isPublished: json['isPublished'] as bool? ?? true,
        teacherName: json['teacherName'] as String? ?? 'Ms. Priya Sharma',
        acknowledgedByParentIds:
            List<String>.from(json['acknowledgedByParentIds'] as List? ?? const []),
        parentQuestions: List<String>.from(json['parentQuestions'] as List? ?? const []),
      );
}
