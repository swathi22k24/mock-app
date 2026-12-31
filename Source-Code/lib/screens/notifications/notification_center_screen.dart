import 'package:material_ui/material_ui.dart';

import '../../models/notification_model.dart';
import '../../models/user_model.dart';
import '../../providers/notification_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({
    super.key,
    required this.currentUser,
    required this.notificationProvider,
  });

  final UserModel currentUser;
  final NotificationProvider notificationProvider;

  String _fmtTime(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void _showPreferencesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: notificationProvider,
        builder: (ctx, _) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Notification Preferences', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            ...NotificationType.values.map(
              (type) => SwitchListTile(
                title: Text(type.label),
                value: notificationProvider.isEnabled(type),
                onChanged: (val) => notificationProvider.setPreference(type, val),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: () => notificationProvider.markAllAsRead(currentUser),
            icon: const Icon(Icons.done_all_rounded),
          ),
          IconButton(
            tooltip: 'Preferences',
            onPressed: () => _showPreferencesSheet(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: notificationProvider,
        builder: (context, _) {
          final items = notificationProvider.notificationsForUser(currentUser);
          if (items.isEmpty) {
            return const AppEmptyView(
              message: 'No notifications yet.',
              icon: Icons.notifications_none_rounded,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final n = items[index];
              return AppCard(
                onTap: () => notificationProvider.markAsRead(n.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(label: n.type.label, tone: StatusTone.info),
                        StatusBadge(
                          label: n.isRead ? 'Read' : 'Unread',
                          tone: n.isRead ? StatusTone.neutral : StatusTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(n.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(_fmtTime(n.timestamp), style: textTheme.bodySmall),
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
