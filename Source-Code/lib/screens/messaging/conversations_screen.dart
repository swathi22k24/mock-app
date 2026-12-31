import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/user_model.dart';
import '../../providers/messaging_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import 'chat_thread_screen.dart';

class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({
    super.key,
    required this.currentUser,
    required this.messagingProvider,
  });

  final UserModel currentUser;
  final MessagingProvider messagingProvider;

  String _fmtTime(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: ListenableBuilder(
        listenable: messagingProvider,
        builder: (context, _) {
          final convs = messagingProvider.conversationsForUser(currentUser);
          if (convs.isEmpty) {
            return const Center(child: Text('No conversations yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: convs.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final c = convs[index];
              final isTeacher = currentUser.role == UserRole.teacher;
              final title = isTeacher
                  ? '${c.parentName} (${c.studentName})'
                  : '${c.teacherName} • ${c.studentName}';
              final unread = isTeacher ? c.unreadForTeacher : c.unreadForParent;
              final lastMsg = c.messages.isNotEmpty ? c.messages.last : null;

              return AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChatThreadScreen(
                      conversationId: c.id,
                      currentUser: currentUser,
                      messagingProvider: messagingProvider,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: const Icon(Icons.person_outline),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: textTheme.titleMedium),
                          if (lastMsg != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              lastMsg.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (lastMsg != null)
                          Text(_fmtTime(lastMsg.timestamp), style: textTheme.bodySmall),
                        if (unread > 0) ...[
                          const SizedBox(height: 4),
                          Badge(label: Text('$unread')),
                        ],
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
