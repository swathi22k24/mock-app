import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/notice_model.dart';
import '../../models/user_model.dart';
import '../../providers/notice_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/translatable_text.dart';

class NoticeBoardScreen extends StatelessWidget {
  const NoticeBoardScreen({
    super.key,
    required this.currentUser,
    required this.noticeProvider,
    required this.studentProvider,
  });

  final UserModel currentUser;
  final NoticeProvider noticeProvider;
  final StudentProvider studentProvider;

  StatusTone _toneForCategory(NoticeCategory category) => switch (category) {
        NoticeCategory.urgent => StatusTone.error,
        NoticeCategory.holiday => StatusTone.success,
        NoticeCategory.examination => StatusTone.warning,
        NoticeCategory.event => StatusTone.info,
        NoticeCategory.schoolNotice => StatusTone.neutral,
      };

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _showPublishDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: 'All Classes');
    var category = NoticeCategory.schoolNotice;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Publish Notice'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<NoticeCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: NoticeCategory.values
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: classCtrl,
                  decoration: const InputDecoration(labelText: 'Target Class (or All Classes)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 3,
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
      await noticeProvider.publishNotice(
        actor: currentUser,
        title: titleCtrl.text,
        body: bodyCtrl.text,
        category: category,
        targetClass: classCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = currentUser.role == UserRole.teacher;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Notices & Announcements')),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              onPressed: () => _showPublishDialog(context),
              icon: const Icon(Icons.campaign_outlined),
              label: const Text('Publish Notice'),
            )
          : null,
      body: ListenableBuilder(
        listenable: Listenable.merge([noticeProvider, studentProvider]),
        builder: (context, _) {
          final children = studentProvider.studentsForUser(currentUser);
          final notices = noticeProvider.noticesForUser(currentUser, children);

          if (notices.isEmpty) {
            return Center(
              child: Text(
                'No notices available.',
                style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: notices.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final n = notices[index];
              final isRead = n.isReadBy(currentUser.id);

              return AppCard(
                onTap: () => noticeProvider.markAsRead(noticeId: n.id, userId: currentUser.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(label: n.category.label, tone: _toneForCategory(n.category)),
                        StatusBadge(
                          label: isRead ? 'Read' : 'Unread',
                          tone: isRead ? StatusTone.neutral : StatusTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(n.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${n.targetClass} • ${_fmt(n.publishedAt)} • ${n.authorName}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TranslatableText(
                      text: n.body,
                      targetLanguage: currentUser.preferredLanguage,
                      style: textTheme.bodyMedium,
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
