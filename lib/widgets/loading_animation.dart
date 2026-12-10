import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// NEXORA loading indicator: three pulsing emerald dots + optional label.
///
/// The generated `assets/animations/loading.json` (Lottie) is reserved for
/// a future lottie dependency; until then this dependency-free animation
/// is used so the app never waits on a missing package or asset.
class NexoraLoadingAnimation extends StatefulWidget {
  const NexoraLoadingAnimation({super.key, this.label});

  final String? label;

  @override
  State<NexoraLoadingAnimation> createState() =>
      _NexoraLoadingAnimationState();
}

class _NexoraLoadingAnimationState extends State<NexoraLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (_, _) {
                final phase = (_controller.value + index / 3) % 1.0;
                final scale = 0.6 + 0.4 * (1 - (phase - 0.5).abs() * 2);
                final opacity = 0.4 + 0.6 * (1 - (phase - 0.5).abs() * 2);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: scale,
                      child: const CircleAvatar(
                        radius: 7,
                        backgroundColor: NexoraColors.brightEmerald,
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: NexoraSpacing.sm),
          Text(
            widget.label!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65),
                ),
          ),
        ],
      ],
    );
  }
}

/// Compact "NEXORA লিখছে…" typing indicator for the chat screen.
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NexoraLoadingAnimation(),
        SizedBox(width: NexoraSpacing.sm),
        Text('NEXORA লিখছে…'),
      ],
    );
  }
}
