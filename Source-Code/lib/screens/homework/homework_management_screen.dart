import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../../providers/homework_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_dialog.dart';
import '../../widgets/status_badge.dart';
import 'homework_form_screen.dart';

class HomeworkManagementScreen extends StatelessWidget {
  const HomeworkManagementScreen({
    super.key,
    required this.actor,
    required this.homeworkProvider,
    required this.studentProvider,
  });

  final UserModel actor;
  final HomeworkProvider homeworkProvider;
  final StudentProvider studentProvider;

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Homework Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HomeworkFormScreen(
              actor: actor,
              homeworkProvider: homeworkProvider,
              studentProvider: studentProvider,
            ),
          ),
        ),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Create Homework'),
      ),
      body: ListenableBuilder(
        listenable: homeworkProvider,
        builder: (context, _) {
          final items = homeworkProvider.items;
          if (items.isEmpty) {
            return Center(
              child: Text(
                'No homework assignments yet.',
                style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final hw = items[index];
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(
                          label: hw.isPublished ? 'Published' : 'Draft',
                          tone: hw.isPublished ? StatusTone.success : StatusTone.neutral,
                        ),
                        Text(
                          'Due ${_formatDate(hw.dueDate)}',
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(hw.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${hw.subject} • ${hw.className}'
                      '${hw.selectedStudentIds.isEmpty ? ' • Whole Class' : ' • ${hw.selectedStudentIds.length} Selected'}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (hw.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(hw.description, style: textTheme.bodyMedium),
                    ],
                    if (hw.attachments.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Attachments: ${hw.attachments.join(', ')}',
                        style: textTheme.bodySmall?.copyWith(color: colors.primary),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => homeworkProvider.togglePublish(actor: actor, id: hw.id),
                          child: Text(hw.isPublished ? 'Unpublish' : 'Publish'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HomeworkFormScreen(
                                actor: actor,
                                homeworkProvider: homeworkProvider,
                                studentProvider: studentProvider,
                                existing: hw,
                              ),
                            ),
                          ),
                          child: const Text('Edit'),
                        ),
                        TextButton(
                          onPressed: () async {
                            final ok = await showAppConfirmDialog(
                              context,
                              title: 'Delete Homework',
                              message: 'Delete "${hw.title}"?',
                              confirmLabel: 'Delete',
                              isDestructive: true,
                            );
                            if (ok) {
                              await homeworkProvider.deleteHomework(actor: actor, id: hw.id);
                            }
                          },
                          child: Text('Delete', style: TextStyle(color: colors.error)),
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
