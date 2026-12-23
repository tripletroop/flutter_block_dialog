import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Plays a one-shot horizontal shake each time [shakeTick] changes.
///
/// Skipped when the platform asks for reduced motion.
class BlockShakeWrapper extends StatelessWidget {
  /// Create a shake wrapper.
  const BlockShakeWrapper({
    super.key,
    required this.shakeTick,
    required this.child,
  });

  /// Incremented to replay the shake.
  final ValueNotifier<int> shakeTick;

  /// The widget to shake.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: shakeTick,
      builder: (context, shakeTick, child) {
        final reduceMotion =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        if (shakeTick == 0 || child == null || reduceMotion) {
          return child ?? const SizedBox.shrink();
        }

        return TweenAnimationBuilder<double>(
          key: ValueKey<int>(shakeTick),
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOut,
          child: child,
          builder: (context, value, child) {
            final wave = math.sin(value * math.pi * 6);
            final damping = 1 - value;
            final dx = wave * 12 * damping;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
        );
      },
      child: child,
    );
  }
}
