import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/student_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/messaging_provider.dart';
import '../../providers/notice_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/remark_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../account/account_settings_screen.dart';
import '../attendance/parent_attendance_screen.dart';
import '../calendar/school_calendar_screen.dart';
import '../homework/parent_homework_screen.dart';
import '../meetings/meeting_requests_screen.dart';
import '../messaging/conversations_screen.dart';
import '../notices/notice_board_screen.dart';
import '../notifications/notification_center_screen.dart';
import '../remarks/progress_remarks_screen.dart';
import '../search/global_search_screen.dart';
import '../students/student_list_screen.dart';

class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({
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
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  String? _selectedStudentId;
  int _unreadNotifications = 2;

  void _showNotificationsSheet() {
    setState(() => _unreadNotifications = 0);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        shrinkWrap: true,
        children: [
          Text('Notifications', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const ListTile(
            leading: Icon(Icons.assignment_outlined),
            title: Text('New Homework Assigned'),
            subtitle: Text('Algebra: Linear Equations Worksheet • Due Tomorrow'),
          ),
          const ListTile(
            leading: Icon(Icons.campaign_outlined),
            title: Text('School Notice'),
            subtitle: Text('Parent-Teacher Conference Schedule is now open.'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Backend-level role guard: throws if non-parent attempts access.
    widget.authProvider.assertRole(UserRole.parent);
    final user = widget.authProvider.currentUser!;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Dashboard'),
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
        listenable: widget.studentProvider,
        builder: (context, _) {
          final children = widget.studentProvider.studentsForUser(user);
          final StudentModel? activeChild = children.isEmpty
              ? null
              : children.firstWhere(
                  (c) => c.id == _selectedStudentId,
                  orElse: () => children.first,
                );

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('Welcome, ${user.name}', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),

              // Child Switcher (shown when parent has linked children)
              if (children.length > 1) ...[
                Text('Select Child', style: textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: children.map((child) {
                    final selected = child.id == activeChild?.id;
                    return ChoiceChip(
                      label: Text('${child.name} (${child.classAndSection})'),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedStudentId = child.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Linked Child Profile Card
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StudentListScreen(
                      currentUser: user,
                      studentProvider: widget.studentProvider,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Text(activeChild?.name.isNotEmpty == true ? activeChild!.name[0] : '?'),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeChild?.name ?? 'No linked child',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            activeChild != null
                                ? '${activeChild.classAndSection} • ${activeChild.admissionNumber}'
                                : 'Tap to view linked profiles',
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Attendance Summary
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ParentAttendanceScreen(
                      parentUser: user,
                      attendanceProvider: widget.attendanceProvider,
                      studentProvider: widget.studentProvider,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.fact_check_outlined, color: colors.primary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Attendance Summary', style: textTheme.titleMedium),
                          Text(
                            activeChild?.className == 'Grade 5'
                                ? '96% Present • 18/19 days this month'
                                : '95% Present • 19/20 days this month',
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const StatusBadge(label: 'Present Today', tone: StatusTone.success),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Homework Updates
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Homework Updates', style: textTheme.titleMedium),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ParentHomeworkScreen(
                          parentUser: user,
                          homeworkProvider: widget.homeworkProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ParentHomeworkScreen(
                      parentUser: user,
                      homeworkProvider: widget.homeworkProvider,
                      studentProvider: widget.studentProvider,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeChild?.className == 'Grade 5'
                                ? 'Fractions & Decimals Practice'
                                : 'Algebra: Linear Equations Worksheet',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text('Due Tomorrow • Mathematics', style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    const StatusBadge(label: 'Pending', tone: StatusTone.warning),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // School Notices
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('School Notices', style: textTheme.titleMedium),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NoticeBoardScreen(
                          currentUser: user,
                          noticeProvider: widget.noticeProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NoticeBoardScreen(
                      currentUser: user,
                      noticeProvider: widget.noticeProvider,
                      studentProvider: widget.studentProvider,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Parent-Teacher Conference', style: textTheme.titleMedium),
                        const StatusBadge(label: 'Today', tone: StatusTone.info),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Slots for Term 2 PTM are now open for booking.', style: textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Progress Remarks
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Progress Remarks', style: textTheme.titleMedium),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProgressRemarksScreen(
                          currentUser: user,
                          remarkProvider: widget.remarkProvider,
                          studentProvider: widget.studentProvider,
                        ),
                      ),
                    ),
                    child: const Text('View all'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProgressRemarksScreen(
                      currentUser: user,
                      remarkProvider: widget.remarkProvider,
                      studentProvider: widget.studentProvider,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mathematics • Ms. Priya Sharma', style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${activeChild?.name ?? "Student"} shows strong problem-solving skills and participates actively in class.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Teacher Messages & Upcoming Meetings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Teacher Messages', style: textTheme.titleMedium),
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
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ConversationsScreen(
                      currentUser: user,
                      messagingProvider: widget.messagingProvider,
                    ),
                  ),
                ),
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.chat_bubble_outline_rounded),
                  title: Text('Ms. Priya Sharma'),
                  subtitle: Text('Extra practice sheet has been uploaded to Homework.'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Upcoming Meetings', style: textTheme.titleMedium),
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
                    child: const Text('Request / View'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MeetingRequestsScreen(
                      currentUser: user,
                      meetingProvider: widget.meetingProvider,
                      studentProvider: widget.studentProvider,
                    ),
                  ),
                ),
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.event_available_outlined),
                  title: Text('Mid-term Progress Review'),
                  subtitle: Text('Thu, 4:00 PM • Ms. Priya Sharma'),
                  trailing: StatusBadge(label: 'Confirmed', tone: StatusTone.success),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
