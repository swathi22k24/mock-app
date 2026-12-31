import 'package:material_ui/material_ui.dart';

import '../services/translation_service.dart';

/// Automatically translates [text] into [targetLanguage] while preserving the
/// original message and offering a "View Original" / "View Translation" toggle.
class TranslatableText extends StatefulWidget {
  const TranslatableText({
    super.key,
    required this.text,
    required this.targetLanguage,
    this.style,
  });

  final String text;
  final String targetLanguage;
  final TextStyle? style;

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  TranslationResult? _result;
  bool _showOriginal = false;

  @override
  void initState() {
    super.initState();
    _translate();
  }

  @override
  void didUpdateWidget(covariant TranslatableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.targetLanguage != widget.targetLanguage) {
      _showOriginal = false;
      _translate();
    }
  }

  Future<void> _translate() async {
    if (widget.targetLanguage == 'en') {
      if (mounted) setState(() => _result = null);
      return;
    }
    final res = await TranslationService.instance.translate(
      text: widget.text,
      targetLanguage: widget.targetLanguage,
    );
    if (mounted) setState(() => _result = res);
  }

  @override
  Widget build(BuildContext context) {
    final res = _result;
    final displayText = (_showOriginal || res == null || !res.isTranslated)
        ? widget.text
        : res.text;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(displayText, style: widget.style),
        if (res != null && res.isTranslated)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: InkWell(
              onTap: () => setState(() => _showOriginal = !_showOriginal),
              child: Text(
                _showOriginal ? 'View Translation' : 'View Original',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          )
        else if (res != null && res.failed)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              'Translation unavailable • Showing original',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
      ],
    );
  }
}
