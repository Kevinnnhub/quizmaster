import 'package:flutter/material.dart';

class TimerRing extends StatelessWidget {
  final int secondsLeft;
  final int totalSeconds;
  const TimerRing({
    super.key,
    required this.secondsLeft,
    required this.totalSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fraction =
        totalSeconds == 0 ? 0.0 : (secondsLeft / totalSeconds).clamp(0.0, 1.0);
    final Color ringColor = secondsLeft <= 5 ? scheme.error : scheme.primary;
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: fraction,
              strokeWidth: 5,
              backgroundColor: scheme.surfaceContainerHighest,
              color: ringColor,
            ),
          ),
          Text(
            '$secondsLeft',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ringColor,
                ),
          ),
        ],
      ),
    );
  }
}
