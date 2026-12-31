enum MeetingStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  rescheduled('Suggested Alternative');

  const MeetingStatus(this.label);
  final String label;
}

class MeetingRequestModel {
  const MeetingRequestModel({
    required this.id,
    required this.parentId,
    required this.parentName,
    required this.teacherId,
    required this.teacherName,
    required this.studentName,
    required this.preferredDate,
    required this.preferredTime,
    required this.reason,
    this.optionalMessage = '',
    this.status = MeetingStatus.pending,
    this.suggestedTiming,
  });

  final String id;
  final String parentId;
  final String parentName;
  final String teacherId;
  final String teacherName;
  final String studentName;
  final DateTime preferredDate;
  final String preferredTime;
  final String reason;
  final String optionalMessage;
  final MeetingStatus status;
  final String? suggestedTiming;

  MeetingRequestModel copyWith({
    MeetingStatus? status,
    String? suggestedTiming,
  }) =>
      MeetingRequestModel(
        id: id,
        parentId: parentId,
        parentName: parentName,
        teacherId: teacherId,
        teacherName: teacherName,
        studentName: studentName,
        preferredDate: preferredDate,
        preferredTime: preferredTime,
        reason: reason,
        optionalMessage: optionalMessage,
        status: status ?? this.status,
        suggestedTiming: suggestedTiming ?? this.suggestedTiming,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'parentId': parentId,
        'parentName': parentName,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'studentName': studentName,
        'preferredDate': preferredDate.toIso8601String(),
        'preferredTime': preferredTime,
        'reason': reason,
        'optionalMessage': optionalMessage,
        'status': status.name,
        'suggestedTiming': suggestedTiming,
      };

  factory MeetingRequestModel.fromJson(Map<String, dynamic> json) =>
      MeetingRequestModel(
        id: json['id'] as String,
        parentId: json['parentId'] as String,
        parentName: json['parentName'] as String,
        teacherId: json['teacherId'] as String,
        teacherName: json['teacherName'] as String,
        studentName: json['studentName'] as String,
        preferredDate: DateTime.parse(json['preferredDate'] as String),
        preferredTime: json['preferredTime'] as String,
        reason: json['reason'] as String,
        optionalMessage: json['optionalMessage'] as String? ?? '',
        status: MeetingStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => MeetingStatus.pending,
        ),
        suggestedTiming: json['suggestedTiming'] as String?,
      );
}
