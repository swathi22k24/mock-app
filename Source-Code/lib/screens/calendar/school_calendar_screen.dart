import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/notice_model.dart';
import '../../models/user_model.dart';
import '../../providers/homework_provider.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/notice_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';

class _CalendarEntry {
  const _CalendarEntry({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.date,
    required this.tone,
  });

  final String title;
  final String subtitle;
  final String category;
  final DateTime date;
  final StatusTone tone;
}

class SchoolCalendarScreen extends StatefulWidget {
  const SchoolCalendarScreen({
    super.key,
    required this.currentUser,
    required this.studentProvider,
    required this.homeworkProvider,
    required this.noticeProvider,
    required this.meetingProvider,
  });

  final UserModel currentUser;
  final StudentProvider studentProvider;
  final HomeworkProvider homeworkProvider;
  final NoticeProvider noticeProvider;
  final MeetingProvider meetingProvider;

  @override
  State<SchoolCalendarScreen> createState() => _SchoolCalendarScreenState();
}

class _SchoolCalendarScreenState extends State<SchoolCalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _filterByDate = false;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _showPublishEventDialog() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: 'All Classes');
    var category = NoticeCategory.event;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Publish Calendar Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Event Title'),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<NoticeCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: NoticeCategory.event, child: Text('Event')),
                    DropdownMenuItem(value: NoticeCategory.holiday, child: Text('Holiday')),
                    DropdownMenuItem(value: NoticeCategory.examination, child: Text('Examination')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: classCtrl,
                  decoration: const InputDecoration(labelText: 'Target Class'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Details'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Publish')),
          ],
        ),
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      await widget.noticeProvider.publishNotice(
        actor: widget.currentUser,
        title: titleCtrl.text,
        body: bodyCtrl.text,
        category: category,
        targetClass: classCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.currentUser.role == UserRole.teacher;

    return Scaffold(
      appBar: AppBar(title: const Text('School Calendar')),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              onPressed: _showPublishEventDialog,
              icon: const Icon(Icons.event_note_outlined),
              label: const Text('Publish Event'),
            )
          : null,
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.studentProvider,
          widget.homeworkProvider,
          widget.noticeProvider,
          widget.meetingProvider,
        ]),
        builder: (context, _) {
          final children = widget.studentProvider.studentsForUser(widget.currentUser);
          final homework = isTeacher
              ? widget.homeworkProvider.items
              : widget.homeworkProvider.homeworkForChildren(children);
          final notices = widget.noticeProvider.noticesForUser(widget.currentUser, children);
          final meetings = widget.meetingProvider.requestsForUser(widget.currentUser);

          final entries = <_CalendarEntry>[
            ...homework.map(
              (h) => _CalendarEntry(
                title: 'Homework Due: ${h.title}',
                subtitle: '${h.subject} • ${h.className}',
                category: 'Homework',
                date: h.dueDate,
                tone: StatusTone.warning,
              ),
            ),
            ...notices.map(
              (n) => _CalendarEntry(
                title: n.title,
                subtitle: '${n.targetClass} • ${n.body}',
                category: n.category.label,
                date: n.publishedAt,
                tone: n.category == NoticeCategory.holiday
                    ? StatusTone.success
                    : n.category == NoticeCategory.examination
                        ? StatusTone.error
                        : StatusTone.info,
              ),
            ),
            ...meetings.map(
              (m) => _CalendarEntry(
                title: 'Meeting: ${m.studentName}',
                subtitle: '${m.preferredTime} • ${m.reason} (${m.status.label})',
                category: 'PTM',
                date: m.preferredDate,
                tone: StatusTone.info,
              ),
            ),
          ]..sort((a, b) => a.date.compareTo(b.date));

          final visible = _filterByDate
              ? entries.where((e) => _sameDay(e.date, _selectedDate)).toList()
              : entries;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2030),
                  onDateChanged: (d) => setState(() {
                    _selectedDate = d;
                    _filterByDate = true;
                  }),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _filterByDate
                        ? 'Events on ${_fmt(_selectedDate)}'
                        : 'All Upcoming Events',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (_filterByDate)
                    TextButton(
                      onPressed: () => setState(() => _filterByDate = false),
                      child: const Text('Show All'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(child: Text('No events for this date.')),
                )
              else
                ...visible.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StatusBadge(label: e.category, tone: e.tone),
                              Text(_fmt(e.date), style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(e.title, style: Theme.of(context).textTheme.titleMedium),
                          Text(e.subtitle, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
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
