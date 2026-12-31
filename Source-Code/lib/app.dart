import 'package:material_ui/material_ui.dart';

import 'core/enums.dart';
import 'core/languages.dart';
import 'providers/attendance_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/homework_provider.dart';
import 'providers/meeting_provider.dart';
import 'providers/messaging_provider.dart';
import 'providers/notice_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/remark_provider.dart';
import 'providers/student_provider.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/parent/parent_dashboard_screen.dart';
import 'screens/teacher/teacher_dashboard_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final AuthProvider _authProvider = AuthProvider();
  final StudentProvider _studentProvider = StudentProvider();
  final HomeworkProvider _homeworkProvider = HomeworkProvider();
  final NoticeProvider _noticeProvider = NoticeProvider();
  final AttendanceProvider _attendanceProvider = AttendanceProvider();
  final RemarkProvider _remarkProvider = RemarkProvider();
  final MessagingProvider _messagingProvider = MessagingProvider();
  final MeetingProvider _meetingProvider = MeetingProvider();
  final NotificationProvider _notificationProvider = NotificationProvider();

  @override
  void initState() {
    super.initState();
    _authProvider.restoreSession();
    _homeworkProvider.load();
    _noticeProvider.load();
    _attendanceProvider.load();
    _remarkProvider.load();
    _messagingProvider.load();
    _meetingProvider.load();
    _notificationProvider.load();
  }

  @override
  void dispose() {
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClassConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: ListenableBuilder(
        listenable: _authProvider,
        builder: (context, _) {
          final user = _authProvider.currentUser;
          final langCode = user?.preferredLanguage ?? 'en';
          final child = user == null
              ? RoleSelectionScreen(authProvider: _authProvider)
              : switch (user.role) {
                  UserRole.teacher => TeacherDashboardScreen(
                      authProvider: _authProvider,
                      studentProvider: _studentProvider,
                      homeworkProvider: _homeworkProvider,
                      noticeProvider: _noticeProvider,
                      attendanceProvider: _attendanceProvider,
                      remarkProvider: _remarkProvider,
                      messagingProvider: _messagingProvider,
                      meetingProvider: _meetingProvider,
                      notificationProvider: _notificationProvider,
                    ),
                  UserRole.parent => ParentDashboardScreen(
                      authProvider: _authProvider,
                      studentProvider: _studentProvider,
                      homeworkProvider: _homeworkProvider,
                      noticeProvider: _noticeProvider,
                      attendanceProvider: _attendanceProvider,
                      remarkProvider: _remarkProvider,
                      messagingProvider: _messagingProvider,
                      meetingProvider: _meetingProvider,
                      notificationProvider: _notificationProvider,
                    ),
                };

          return Directionality(
            textDirection: AppLanguage.directionFor(langCode),
            child: child,
          );
        },
      ),
    );
  }
}
