import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/messaging_provider.dart';
import '../../providers/notice_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/remark_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/teacher_data_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../account/account_settings_screen.dart';
import '../attendance/teacher_attendance_screen.dart';
import '../calendar/school_calendar_screen.dart';
import '../homework/homework_management_screen.dart';
import '../meetings/meeting_requests_screen.dart';
import '../messaging/conversations_screen.dart';
import '../notices/notice_board_screen.dart';
import '../notifications/notification_center_screen.dart';
import '../remarks/progress_remarks_screen.dart';
import '../search/global_search_screen.dart';
import '../students/student_list_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({
    super.key,
    required this.authProvider,
    required this.studentProvider,
    required this.homeworkProvider,
    required this.noticeProvider,
    required this.attendanceProvider,
    required this.remarkProvider,
    required this.messagingProvider,
    required this.meetingProvider,
    required this.notificationProvider,
  });

  final AuthProvider authProvider;
  final StudentProvider studentProvider;
  final HomeworkProvider homeworkProvider;
  final NoticeProvider noticeProvider;
  final AttendanceProvider attendanceProvider;
  final RemarkProvider remarkProvider;
  final MessagingProvider messagingProvider;
  final MeetingProvider meetingProvider;
  final NotificationProvider notificationProvider;

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final TeacherDataProvider _dataProvider = TeacherDataProvider();

  @override
  void dispose() {
    _dataProvider.dispose();
    super.dispose();
  }

  Future<void> _showCreateHomeworkDialog() async {
    final titleCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: _dataProvider.classes.first);
    final dueCtrl = TextEditingController(text: 'Fri, 2 Jan');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Homework'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: classCtrl, decoration: const InputDecoration(labelText: 'Class')),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: dueCtrl, decoration: const InputDecoration(labelText: 'Due Date')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Assign')),
        ],
      ),
    );
    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      _dataProvider.addHomework(
        title: titleCtrl.text,
        className: classCtrl.text,
        dueDate: dueCtrl.text,
      );
    }
  }

  Future<void> _showPublishNoticeDialog() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Publish Notice'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Publish')),
        ],
      ),
    );
    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      _dataProvider.addNotice(
        title: titleCtrl.text,
        body: bodyCtrl.text,
        audience: 'All Classes',
      );
    }
  }

  Future<void> _showMarkAttendanceDialog() async {
    final presentCtrl = TextEditingController(text: '${_dataProvider.presentToday}');
    final absentCtrl = TextEditingController(text: '${_dataProvider.absentToday}');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark Today\'s Attendance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: presentCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Present Count'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: absentCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Absent Count'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved == true) {
      _dataProvider.updateAttendance(
        present: int.tryParse(presentCtrl.text) ?? _dataProvider.presentToday,
        absent: int.tryParse(absentCtrl.text) ?? _dataProvider.absentToday,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Backend-level role guard: throws if non-teacher attempts access.
    widget.authProvider.assertRole(UserRole.teacher);
    final user = widget.authProvider.currentUser!;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GlobalSearchScreen(
                  currentUser: user,
                  studentProvider: widget.studentProvider,
                  homeworkProvider: widget.homeworkProvider,
                  noticeProvider: widget.noticeProvider,
                  attendanceProvider: widget.attendanceProvider,
                  remarkProvider: widget.remarkProvider,
                  messagingProvider: widget.messagingProvider,
                ),
              ),
            ),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'School Calendar',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SchoolCalendarScreen(
                  currentUser: user,
                  studentProvider: widget.studentProvider,
                  homeworkProvider: widget.homeworkProvider,
                  noticeProvider: widget.noticeProvider,
                  meetingProvider: widget.meetingProvider,
                ),
              ),
            ),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          ListenableBuilder(
            listenable: widget.notificationProvider,
            builder: (context, _) {
              final unread = widget.notificationProvider.unreadCountForUser(user);
              return IconButton(
                tooltip: 'Notifications',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NotificationCenterScreen(
                      currentUser: user,
                      notificationProvider: widget.notificationProvider,
                    ),
                  ),
                ),
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Account settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AccountSettingsScreen(authProvider: widget.authProvider),
              ),
            ),
            icon: const Icon(Icons.manage_accounts_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: widget.authProvider.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.studentProvider, _dataProvider]),
        builder: (context, _) {
          final students = widget.studentProvider.studentsForUser(user);
          final totalAttendance = _dataProvider.presentToday + _dataProvider.absentToday;
          final attendanceRate = totalAttendance == 0
              ? 0
              : ((_dataProvider.presentToday / totalAttendance) * 100).round();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('Welcome, ${user.name}', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),

              // Metrics Grid
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width > 600 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.55,
                children: [
                  _MetricCard(
                    label: 'Assigned Students',
                    value: '${students.length}',
                    icon: Icons.groups_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => StudentListScreen(
                          currentUser: user,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                  ),
                  _MetricCard(
                    label: 'Classes',
                    value: '${_dataProvider.classes.length}',
                    icon: Icons.class_outlined,
                  ),
                  _MetricCard(
                    label: 'Homework',
                    value: '${_dataProvider.homeworkList.length}',
                    icon: Icons.assignment_outlined,
                  ),
                  _MetricCard(
                    label: 'Pending Responses',
                    value: '${_dataProvider.totalPendingResponses}',
                    icon: Icons.mark_chat_unread_outlined,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Quick Actions
              Text('Quick Actions', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppButton(
                    label: 'Manage Homework',
                    icon: Icons.add_task_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HomeworkManagementScreen(
                          actor: user,
                          homeworkProvider: widget.homeworkProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                  ),
                  AppButton(
                    label: 'Notices',
                    icon: Icons.campaign_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NoticeBoardScreen(
                          currentUser: user,
                          noticeProvider: widget.noticeProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                  ),
                  AppButton(
                    label: 'Mark Attendance',
                    icon: Icons.fact_check_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TeacherAttendanceScreen(
                          actor: user,
                          attendanceProvider: widget.attendanceProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                  ),
                  AppButton(
                    label: 'Progress Remarks',
                    icon: Icons.rate_review_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProgressRemarksScreen(
                          currentUser: user,
                          remarkProvider: widget.remarkProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Attendance Summary
              AppCard(
                child: Row(
                  children: [
                    Icon(Icons.pie_chart_outline_rounded, color: colors.primary, size: 32),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Today\'s Attendance Summary', style: textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${_dataProvider.presentToday} Present • ${_dataProvider.absentToday} Absent',
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(label: '$attendanceRate%', tone: StatusTone.success),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Recent Notices
              Text('Recent Notices', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ..._dataProvider.notices.take(2).map(
                    (n) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(n.title, style: textTheme.titleMedium)),
                                StatusBadge(label: n.dateLabel, tone: StatusTone.info),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(n.body, style: textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.md),

              // Parent Messages
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Parent Messages', style: textTheme.titleMedium),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ConversationsScreen(
                          currentUser: user,
                          messagingProvider: widget.messagingProvider,
                        ),
                      ),
                    ),
                    child: const Text('Open Inbox'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._dataProvider.parentMessages.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${m.parentName} (${m.studentName})', style: textTheme.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(m.preview, style: textTheme.bodyMedium),
                                ],
                              ),
                            ),
                            if (m.unread) const StatusBadge(label: 'New', tone: StatusTone.warning),
                          ],
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.md),

              // Meeting Requests
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Meeting Requests', style: textTheme.titleMedium),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MeetingRequestsScreen(
                          currentUser: user,
                          meetingProvider: widget.meetingProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                    child: const Text('Manage'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._dataProvider.meetingRequests.map(
                    (req) => AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${req.parentName} • ${req.requestedSlot}', style: textTheme.titleMedium),
                              StatusBadge(
                                label: req.status,
                                tone: req.status == 'Approved'
                                    ? StatusTone.success
                                    : req.status == 'Declined'
                                        ? StatusTone.error
                                        : StatusTone.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('${req.studentName}: ${req.topic}', style: textTheme.bodyMedium),
                          if (req.status == 'Pending') ...[
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                FilledButton(
                                  onPressed: () => _dataProvider.updateMeetingStatus(req.id, 'Approved'),
                                  child: const Text('Approve'),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                OutlinedButton(
                                  onPressed: () => _dataProvider.updateMeetingStatus(req.id, 'Declined'),
                                  child: const Text('Decline'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: colors.primary),
          Text(value, style: textTheme.headlineMedium),
          Text(label, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}
