import 'package:flutter/material.dart';

enum AnswerTileState { idle, correct, wrongSelected, dimmed }

class AnswerOptionTile extends StatelessWidget {
  final String letter; // 'A', 'B', 'C', 'D'
  final String text;
  final AnswerTileState state;
  final VoidCallback? onTap;

  const AnswerOptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    late final Color bg;
    late final Color fg;
    late final Color border;
    IconData? trailingIcon;

    switch (state) {
      case AnswerTileState.idle:
        bg = scheme.surfaceContainerHigh;
        fg = scheme.onSurface;
        border = scheme.outlineVariant;
        break;
      case AnswerTileState.correct:
        bg = isDark ? Colors.green.shade900 : Colors.green.shade100;
        fg = isDark ? Colors.green.shade100 : Colors.green.shade900;
        border = isDark ? Colors.green.shade400 : Colors.green.shade400;
        trailingIcon = Icons.check_circle;
        break;
      case AnswerTileState.wrongSelected:
        bg = isDark ? Colors.red.shade900 : Colors.red.shade100;
        fg = isDark ? Colors.red.shade100 : Colors.red.shade900;
        border = isDark ? Colors.red.shade400 : Colors.red.shade400;
        trailingIcon = Icons.cancel;
        break;
      case AnswerTileState.dimmed:
        bg = scheme.surfaceContainerHighest;
        fg = scheme.onSurfaceVariant;
        border = scheme.outlineVariant;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: state == AnswerTileState.idle ? onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.2),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: fg.withValues(alpha: 0.12),
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: fg),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
