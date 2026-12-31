import 'package:material_ui/material_ui.dart';

class HomeworkSummary {
  const HomeworkSummary({
    required this.id,
    required this.title,
    required this.className,
    required this.dueDate,
    this.pendingResponses = 0,
  });

  final String id;
  final String title;
  final String className;
  final String dueDate;
  final int pendingResponses;
}

class NoticeSummary {
  const NoticeSummary({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.dateLabel,
  });

  final String id;
  final String title;
  final String body;
  final String audience;
  final String dateLabel;
}

class ParentMessageSummary {
  const ParentMessageSummary({
    required this.id,
    required this.parentName,
    required this.studentName,
    required this.preview,
    required this.timeLabel,
    this.unread = false,
  });

  final String id;
  final String parentName;
  final String studentName;
  final String preview;
  final String timeLabel;
  final bool unread;
}

class MeetingRequestSummary {
  const MeetingRequestSummary({
    required this.id,
    required this.parentName,
    required this.studentName,
    required this.requestedSlot,
    required this.topic,
    this.status = 'Pending',
  });

  final String id;
  final String parentName;
  final String studentName;
  final String requestedSlot;
  final String topic;
  final String status;

  MeetingRequestSummary copyWith({String? status}) => MeetingRequestSummary(
        id: id,
        parentName: parentName,
        studentName: studentName,
        requestedSlot: requestedSlot,
        topic: topic,
        status: status ?? this.status,
      );
}

class TeacherDataProvider extends ChangeNotifier {
  final List<String> classes = ['Grade 8 - A', 'Grade 8 - B', 'Grade 5 - B'];

  int presentToday = 28;
  int absentToday = 2;

  final List<HomeworkSummary> homeworkList = [
    const HomeworkSummary(
      id: 'hw-1',
      title: 'Algebra: Linear Equations Worksheet',
      className: 'Grade 8 - A',
      dueDate: 'Tomorrow',
      pendingResponses: 4,
    ),
    const HomeworkSummary(
      id: 'hw-2',
      title: 'Fractions & Decimals Practice',
      className: 'Grade 5 - B',
      dueDate: 'Fri, 2 Jan',
      pendingResponses: 2,
    ),
  ];

  final List<NoticeSummary> notices = [
    const NoticeSummary(
      id: 'n-1',
      title: 'Parent-Teacher Conference Schedule',
      body: 'Slots for Term 2 PTM are now open for booking.',
      audience: 'All Classes',
      dateLabel: 'Today',
    ),
    const NoticeSummary(
      id: 'n-2',
      title: 'Science Fair Project Guidelines',
      body: 'Submission of project abstracts is due next Monday.',
      audience: 'Grade 8 - A',
      dateLabel: 'Yesterday',
    ),
  ];

  final List<ParentMessageSummary> parentMessages = [
    const ParentMessageSummary(
      id: 'm-1',
      parentName: 'Mr. Arjun Nair',
      studentName: 'Aarav Nair',
      preview: 'Could you share the extra practice sheet for chapter 4?',
      timeLabel: '10:15 AM',
      unread: true,
    ),
    const ParentMessageSummary(
      id: 'm-2',
      parentName: 'Mrs. Meera Verma',
      studentName: 'Rohan Verma',
      preview: 'Thank you for the update on Rohan\'s math quiz!',
      timeLabel: 'Yesterday',
    ),
  ];

  final List<MeetingRequestSummary> meetingRequests = [
    const MeetingRequestSummary(
      id: 'mr-1',
      parentName: 'Mr. Arjun Nair',
      studentName: 'Aarav Nair',
      requestedSlot: 'Thu, 4:00 PM',
      topic: 'Mid-term math progress',
    ),
  ];

  int get totalPendingResponses =>
      homeworkList.fold(0, (sum, hw) => sum + hw.pendingResponses) +
      parentMessages.where((m) => m.unread).length;

  void addHomework({
    required String title,
    required String className,
    required String dueDate,
  }) {
    homeworkList.insert(
      0,
      HomeworkSummary(
        id: 'hw-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        className: className.trim(),
        dueDate: dueDate.trim(),
      ),
    );
    notifyListeners();
  }

  void addNotice({
    required String title,
    required String body,
    required String audience,
  }) {
    notices.insert(
      0,
      NoticeSummary(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        body: body.trim(),
        audience: audience.trim(),
        dateLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  void updateAttendance({required int present, required int absent}) {
    presentToday = present;
    absentToday = absent;
    notifyListeners();
  }

  void updateMeetingStatus(String id, String status) {
    final idx = meetingRequests.indexWhere((m) => m.id == id);
    if (idx != -1) {
      meetingRequests[idx] = meetingRequests[idx].copyWith(status: status);
      notifyListeners();
    }
  }
}
