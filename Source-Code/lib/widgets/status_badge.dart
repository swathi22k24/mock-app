import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum StatusTone { success, warning, error, info, neutral }

/// Compact semantic pill for attendance, homework, and meeting statuses.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      StatusTone.success => (AppColors.successContainer, AppColors.success),
      StatusTone.warning => (AppColors.warningContainer, AppColors.warning),
      StatusTone.error => (AppColors.errorContainer, AppColors.error),
      StatusTone.info => (AppColors.infoContainer, AppColors.info),
      StatusTone.neutral => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
