import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Reusable accessible card with responsive padding and optional tap target.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final resolvedPadding = padding ??
        EdgeInsets.all(width < 360 ? AppSpacing.md - 4 : AppSpacing.md);

    final content = Padding(padding: resolvedPadding, child: child);

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(onTap: onTap, child: content)
            : content,
      ),
    );
  }
}
