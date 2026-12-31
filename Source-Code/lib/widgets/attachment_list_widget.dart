import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/attachment_service.dart';
import '../theme/app_theme.dart';

class AttachmentListWidget extends StatelessWidget {
  const AttachmentListWidget({
    super.key,
    required this.attachments,
    required this.currentUser,
  });

  final List<String> attachments;
  final UserModel currentUser;

  void _showPreview(BuildContext context, String fileName) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(fileName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file_outlined, size: 48),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Preview ready for "$fileName".\nAuthorized for ${currentUser.name}.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final msg = await AttachmentService.instance.downloadAttachment(
                user: currentUser,
                fileName: fileName,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Download'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: attachments
          .map(
            (file) => ActionChip(
              avatar: const Icon(Icons.attach_file_rounded, size: 16),
              label: Text(file),
              onPressed: () => _showPreview(context, file),
            ),
          )
          .toList(),
    );
  }
}
