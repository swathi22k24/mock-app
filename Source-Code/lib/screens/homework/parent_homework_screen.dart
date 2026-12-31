import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../../providers/homework_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/attachment_list_widget.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/translatable_text.dart';

class ParentHomeworkScreen extends StatelessWidget {
  const ParentHomeworkScreen({
    super.key,
    required this.parentUser,
    required this.homeworkProvider,
    required this.studentProvider,
  });

  final UserModel parentUser;
  final HomeworkProvider homeworkProvider;
  final StudentProvider studentProvider;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _showAskDialog(BuildContext context, String homeworkId, String title) async {
    final ctrl = TextEditingController();
    final sent = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ask Teacher • $title'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Your question',
            hintText: 'Write a question for the teacher...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send')),
        ],
      ),
    );
    if (sent == true && ctrl.text.trim().isNotEmpty) {
      await homeworkProvider.askQuestion(
        homeworkId: homeworkId,
        parentName: parentUser.name,
        question: ctrl.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Question sent to teacher.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Homework Assignments')),
      body: ListenableBuilder(
        listenable: Listenable.merge([homeworkProvider, studentProvider]),
        builder: (context, _) {
          final children = studentProvider.studentsForUser(parentUser);
          final assignments = homeworkProvider.homeworkForChildren(children);

          if (assignments.isEmpty) {
            return Center(
              child: Text(
                'No homework assignments for your children yet.',
                style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: assignments.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final hw = assignments[index];
              final isAck = hw.acknowledgedByParentIds.contains(parentUser.id);

              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(label: hw.subject, tone: StatusTone.info),
                        StatusBadge(
                          label: isAck ? 'Acknowledged' : 'Pending',
                          tone: isAck ? StatusTone.success : StatusTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(hw.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Teacher: ${hw.teacherName} • ${hw.className}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Assigned: ${_fmt(hw.assignedDate)}  •  Deadline: ${_fmt(hw.dueDate)}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (hw.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TranslatableText(
                        text: hw.description,
                        targetLanguage: parentUser.preferredLanguage,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                    if (hw.attachments.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AttachmentListWidget(
                        attachments: hw.attachments,
                        currentUser: parentUser,
                      ),
                    ],
                    if (hw.parentQuestions.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Questions', style: textTheme.labelMedium),
                            ...hw.parentQuestions.map((q) => Text(q, style: textTheme.bodySmall)),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _showAskDialog(context, hw.id, hw.title),
                          icon: const Icon(Icons.question_answer_outlined, size: 18),
                          label: const Text('Ask Teacher'),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        FilledButton.icon(
                          onPressed: isAck
                              ? null
                              : () => homeworkProvider.acknowledgeHomework(
                                    homeworkId: hw.id,
                                    parentId: parentUser.id,
                                  ),
                          icon: Icon(isAck ? Icons.check_circle : Icons.check_circle_outline, size: 18),
                          label: Text(isAck ? 'Acknowledged' : 'Acknowledge'),
                        ),
                      ],
                    ),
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
