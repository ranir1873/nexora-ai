import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Animated voice waveform (neon emerald bars), as in the reference
/// AI Voice Assistant screen. Drawn with CustomPaint — no asset needed.
class AnimatedWaveform extends StatefulWidget {
  const AnimatedWaveform({
    super.key,
    this.height = 64,
    this.barCount = 28,
    this.isActive = true,
  });

  final double height;
  final int barCount;
  final bool isActive;

  @override
  State<AnimatedWaveform> createState() => _AnimatedWaveformState();
}

class _AnimatedWaveformState extends State<AnimatedWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) {
          return CustomPaint(
            painter: _WaveformPainter(
              progress: _controller.value,
              barCount: widget.barCount,
              isActive: widget.isActive,
            ),
          );
        },
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.progress,
    required this.barCount,
    required this.isActive,
  });

  final double progress;
  final int barCount;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = size.width / barCount;
    for (var i = 0; i < barCount; i++) {
      final phase = (progress * 2 + i / barCount) % 1.0;
      final envelope = 0.35 + 0.65 * math.sin(i / barCount * math.pi);
      final amp = isActive
          ? (0.25 + 0.75 * (0.5 + 0.5 * math.sin(phase * math.pi * 2))) *
              envelope
          : 0.3 * envelope;
      final barHeight = size.height * amp;
      final x = i * barWidth + barWidth * 0.2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + barWidth * 0.3, size.height / 2),
          width: barWidth * 0.6,
          height: barHeight,
        ),
        const Radius.circular(3),
      );
      final paint = Paint()
        ..shader = const LinearGradient(
          colors: [
            NexoraColors.neonEmerald,
            NexoraColors.brightEmerald,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isActive != isActive;
  }
}
