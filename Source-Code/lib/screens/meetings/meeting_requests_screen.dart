import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/meeting_model.dart';
import '../../models/user_model.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';

class MeetingRequestsScreen extends StatelessWidget {
  const MeetingRequestsScreen({
    super.key,
    required this.currentUser,
    required this.meetingProvider,
    required this.studentProvider,
  });

  final UserModel currentUser;
  final MeetingProvider meetingProvider;
  final StudentProvider studentProvider;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  StatusTone _toneForStatus(MeetingStatus s) => switch (s) {
        MeetingStatus.approved => StatusTone.success,
        MeetingStatus.rejected => StatusTone.error,
        MeetingStatus.rescheduled => StatusTone.info,
        MeetingStatus.pending => StatusTone.warning,
      };

  Future<void> _showRequestDialog(BuildContext context) async {
    final children = studentProvider.studentsForUser(currentUser);
    if (children.isEmpty) return;

    var selectedChild = children.first;
    var preferredDate = DateTime.now().add(const Duration(days: 1));
    final timeCtrl = TextEditingController(text: '4:00 PM');
    final reasonCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Request Meeting'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField(
                  initialValue: selectedChild,
                  decoration: const InputDecoration(labelText: 'Child'),
                  items: children
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedChild = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: preferredDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => preferredDate = picked);
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('Date: ${_fmt(preferredDate)}'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(labelText: 'Preferred Time'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'Reason'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: msgCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Optional Message'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
          ],
        ),
      ),
    );

    if (saved == true && reasonCtrl.text.trim().isNotEmpty) {
      await meetingProvider.createRequest(
        parent: currentUser,
        studentName: selectedChild.name,
        preferredDate: preferredDate,
        preferredTime: timeCtrl.text,
        reason: reasonCtrl.text,
        optionalMessage: msgCtrl.text,
      );
    }
  }

  Future<void> _showSuggestDialog(BuildContext context, String requestId) async {
    final ctrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Suggest Alternative Timing'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Alternative Date & Time',
            hintText: 'e.g. Mon, 4 Jan at 3:30 PM',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
        ],
      ),
    );
    if (saved == true && ctrl.text.trim().isNotEmpty) {
      await meetingProvider.respondToRequest(
        teacher: currentUser,
        requestId: requestId,
        status: MeetingStatus.rescheduled,
        suggestedTiming: ctrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = currentUser.role == UserRole.teacher;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Meeting Requests')),
      floatingActionButton: !isTeacher
          ? FloatingActionButton.extended(
              onPressed: () => _showRequestDialog(context),
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('Request Meeting'),
            )
          : null,
      body: ListenableBuilder(
        listenable: meetingProvider,
        builder: (context, _) {
          final requests = meetingProvider.requestsForUser(currentUser);
          if (requests.isEmpty) {
            return const Center(child: Text('No meeting requests yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final r = requests[index];
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isTeacher ? '${r.parentName} (${r.studentName})' : '${r.teacherName} • ${r.studentName}',
                          style: textTheme.titleMedium,
                        ),
                        StatusBadge(label: r.status.label, tone: _toneForStatus(r.status)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_fmt(r.preferredDate)} at ${r.preferredTime} • ${r.reason}',
                      style: textTheme.bodyMedium,
                    ),
                    if (r.optionalMessage.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        r.optionalMessage,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                    if (r.suggestedTiming != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Suggested: ${r.suggestedTiming}',
                        style: textTheme.bodySmall?.copyWith(color: colors.primary),
                      ),
                    ],
                    if (isTeacher && r.status == MeetingStatus.pending) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          FilledButton(
                            onPressed: () => meetingProvider.respondToRequest(
                              teacher: currentUser,
                              requestId: r.id,
                              status: MeetingStatus.approved,
                            ),
                            child: const Text('Approve'),
                          ),
                          OutlinedButton(
                            onPressed: () => meetingProvider.respondToRequest(
                              teacher: currentUser,
                              requestId: r.id,
                              status: MeetingStatus.rejected,
                            ),
                            child: const Text('Reject'),
                          ),
                          TextButton(
                            onPressed: () => _showSuggestDialog(context, r.id),
                            child: const Text('Suggest Time'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
