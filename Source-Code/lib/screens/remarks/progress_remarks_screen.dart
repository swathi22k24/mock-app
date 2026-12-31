import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/remark_model.dart';
import '../../models/user_model.dart';
import '../../providers/remark_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/translatable_text.dart';

class ProgressRemarksScreen extends StatelessWidget {
  const ProgressRemarksScreen({
    super.key,
    required this.currentUser,
    required this.remarkProvider,
    required this.studentProvider,
  });

  final UserModel currentUser;
  final RemarkProvider remarkProvider;
  final StudentProvider studentProvider;

  StatusTone _toneForCategory(RemarkCategory c) => switch (c) {
        RemarkCategory.achievement => StatusTone.success,
        RemarkCategory.improvement => StatusTone.warning,
        RemarkCategory.behavioural => StatusTone.info,
        RemarkCategory.performance => StatusTone.info,
        RemarkCategory.academic => StatusTone.neutral,
      };

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _showAddRemarkDialog(BuildContext context) async {
    final students = studentProvider.studentsForUser(currentUser);
    if (students.isEmpty) return;

    var selectedStudent = students.first;
    var category = RemarkCategory.academic;
    final subjectCtrl = TextEditingController(text: 'Mathematics');
    final noteCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Progress Remark'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField(
                  initialValue: selectedStudent,
                  decoration: const InputDecoration(labelText: 'Student'),
                  items: students
                      .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedStudent = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<RemarkCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: RemarkCategory.values
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: subjectCtrl,
                  decoration: const InputDecoration(labelText: 'Subject'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: noteCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Remark / Observation'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (saved == true && noteCtrl.text.trim().isNotEmpty) {
      await remarkProvider.addRemark(
        actor: currentUser,
        student: selectedStudent,
        subject: subjectCtrl.text,
        category: category,
        note: noteCtrl.text,
      );
    }
  }

  Future<void> _showReplyDialog(BuildContext context, String remarkId) async {
    final ctrl = TextEditingController();
    final sent = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply to Teacher'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Your response'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
        ],
      ),
    );
    if (sent == true && ctrl.text.trim().isNotEmpty) {
      await remarkProvider.addParentReply(remarkId: remarkId, reply: ctrl.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = currentUser.role == UserRole.teacher;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & Remarks')),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              onPressed: () => _showAddRemarkDialog(context),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Add Remark'),
            )
          : null,
      body: ListenableBuilder(
        listenable: Listenable.merge([remarkProvider, studentProvider]),
        builder: (context, _) {
          final children = studentProvider.studentsForUser(currentUser);
          final remarks = remarkProvider.remarksForUser(currentUser, children);

          if (remarks.isEmpty) {
            return const Center(child: Text('No progress remarks yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: remarks.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final r = remarks[index];
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(label: r.category.label, tone: _toneForCategory(r.category)),
                        Text(_fmt(r.createdAt), style: textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('${r.studentName} • ${r.subject}', style: textTheme.titleMedium),
                    Text(
                      'By ${r.teacherName}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TranslatableText(
                      text: r.note,
                      targetLanguage: currentUser.preferredLanguage,
                      style: textTheme.bodyMedium,
                    ),
                    if (r.parentReply != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('Parent Reply: ${r.parentReply}', style: textTheme.bodySmall),
                      ),
                    ] else if (!isTeacher) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _showReplyDialog(context, r.id),
                          icon: const Icon(Icons.reply_rounded, size: 18),
                          label: const Text('Reply'),
                        ),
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
