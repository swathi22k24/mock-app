import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/messaging_provider.dart';
import '../../providers/notice_provider.dart';
import '../../providers/remark_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';

class _SearchItem {
  const _SearchItem({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.date,
    this.childName,
  });

  final String category;
  final String title;
  final String subtitle;
  final DateTime date;
  final String? childName;
}

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.currentUser,
    required this.studentProvider,
    required this.homeworkProvider,
    required this.noticeProvider,
    required this.attendanceProvider,
    required this.remarkProvider,
    required this.messagingProvider,
  });

  final UserModel currentUser;
  final StudentProvider studentProvider;
  final HomeworkProvider homeworkProvider;
  final NoticeProvider noticeProvider;
  final AttendanceProvider attendanceProvider;
  final RemarkProvider remarkProvider;
  final MessagingProvider messagingProvider;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _queryCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedChild = 'All';
  DateTime? _selectedDate;

  static const _categories = [
    'All',
    'Homework',
    'Notices',
    'Attendance',
    'Remarks',
    'Messages',
  ];

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final students = widget.studentProvider.studentsForUser(widget.currentUser);
    final childNames = ['All', ...students.map((s) => s.name)];
    final query = _queryCtrl.text.trim().toLowerCase();

    final allItems = <_SearchItem>[
      ...widget.homeworkProvider.items.map(
        (h) => _SearchItem(
          category: 'Homework',
          title: h.title,
          subtitle: '${h.subject} • ${h.className}',
          date: h.assignedDate,
        ),
      ),
      ...widget.noticeProvider.noticesForUser(widget.currentUser, students).map(
            (n) => _SearchItem(
              category: 'Notices',
              title: n.title,
              subtitle: '${n.category.label} • ${n.body}',
              date: n.publishedAt,
            ),
          ),
      ...widget.attendanceProvider.recordsForChildren(students).map(
            (a) => _SearchItem(
              category: 'Attendance',
              title: '${a.studentName} • ${a.status.label}',
              subtitle: '${a.className} - ${a.section}',
              date: a.date,
              childName: a.studentName,
            ),
          ),
      ...widget.remarkProvider.remarksForUser(widget.currentUser, students).map(
            (r) => _SearchItem(
              category: 'Remarks',
              title: '${r.studentName} • ${r.subject}',
              subtitle: r.note,
              date: r.createdAt,
              childName: r.studentName,
            ),
          ),
      ...widget.messagingProvider.conversationsForUser(widget.currentUser).expand(
            (c) => c.messages.map(
              (m) => _SearchItem(
                category: 'Messages',
                title: '${m.senderName} (${c.studentName})',
                subtitle: m.text,
                date: m.timestamp,
                childName: c.studentName,
              ),
            ),
          ),
    ];

    final filtered = allItems.where((item) {
      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }
      if (_selectedChild != 'All' && item.childName != _selectedChild) {
        return false;
      }
      if (_selectedDate != null && !_sameDay(item.date, _selectedDate!)) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay = '${item.title} ${item.subtitle} ${item.category}'.toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Communication History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                TextField(
                  controller: _queryCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search homework, notices, remarks, messages...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _queryCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories
                        .map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: _selectedCategory == cat,
                              onSelected: (_) => setState(() => _selectedCategory = cat),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedChild,
                        decoration: const InputDecoration(labelText: 'Child Filter'),
                        items: childNames
                            .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedChild = v);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(_selectedDate == null ? 'Any Date' : _fmt(_selectedDate!)),
                    ),
                    if (_selectedDate != null)
                      IconButton(
                        onPressed: () => setState(() => _selectedDate = null),
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No matching records found.'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                StatusBadge(label: item.category, tone: StatusTone.info),
                                Text(_fmt(item.date), style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                            Text(item.subtitle, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
