import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Glowing emerald "N" logo, drawn with CustomPaint (no asset needed).
///
/// Matches the reference: a bold angular N in an emerald gradient with a
/// soft neon glow behind it.
class NexoraLogo extends StatelessWidget {
  const NexoraLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NLogoPainter(),
      ),
    );
  }
}

class _NLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft glow behind the N.
    final glowPaint = Paint()
      ..color = NexoraColors.brightEmerald.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.42, glowPaint);

    // The N: left stem, diagonal, right stem — slightly italic, angular.
    final nPath = Path()
      ..moveTo(w * 0.16, h * 0.92)
      ..lineTo(w * 0.16, h * 0.08)
      ..lineTo(w * 0.34, h * 0.08)
      ..lineTo(w * 0.66, h * 0.68)
      ..lineTo(w * 0.66, h * 0.08)
      ..lineTo(w * 0.84, h * 0.08)
      ..lineTo(w * 0.84, h * 0.92)
      ..lineTo(w * 0.66, h * 0.92)
      ..lineTo(w * 0.34, h * 0.32)
      ..lineTo(w * 0.34, h * 0.92)
      ..close();

    final gradient = LinearGradient(
      colors: const [
        NexoraColors.neonEmerald,
        NexoraColors.brightEmerald,
        NexoraColors.emerald,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;
    canvas.drawPath(nPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small glowing "N" badge used in app bars (with the app name beside it).
class NexoraLogoBadge extends StatelessWidget {
  const NexoraLogoBadge({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.25),
        gradient: NexoraGradients.emerald,
        boxShadow: [
          BoxShadow(
            color: NexoraColors.brightEmerald.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'N',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.6,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}

/// Neural-network "brain" art, drawn with CustomPaint: glowing nodes +
/// connecting lines on a dark background. Used as the AI Chat header when
/// the generated brain asset does not fit the space.
class NeuralBrainArt extends StatelessWidget {
  const NeuralBrainArt({super.key, this.height = 170});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _NeuralBrainPainter(),
      ),
    );
  }
}

class _NeuralBrainPainter extends CustomPainter {
  final _rand = math.Random(42);

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[];
    // Roughly brain-shaped cloud of nodes.
    for (var i = 0; i < 26; i++) {
      final t = _rand.nextDouble() * math.pi * 2;
      final r = 0.32 + _rand.nextDouble() * 0.18;
      final cx = size.width / 2 + math.cos(t) * size.width * r * 0.9;
      final cy = size.height / 2 +
          math.sin(t) * size.height * r * 0.85 -
          size.height * 0.04;
      points.add(Offset(cx, cy));
    }

    final linePaint = Paint()
      ..color = NexoraColors.brightEmerald.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 0; i < points.length; i++) {
      for (var j = i + 1; j < points.length; j++) {
        if ((points[i] - points[j]).distance < size.width * 0.22) {
          canvas.drawLine(points[i], points[j], linePaint);
        }
      }
    }

    for (final p in points) {
      final glow = Paint()
        ..color = NexoraColors.neonEmerald.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(p, 7, glow);
      final dot = Paint()..color = NexoraColors.neonEmerald;
      canvas.drawCircle(p, 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Gold crown icon, drawn with CustomPaint (no Material crown icon exists).
/// Used in app bars across the app, as in the v2 reference.
class CrownIcon extends StatelessWidget {
  const CrownIcon({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CrownPainter()),
    );
  }
}

class _CrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.05, h * 0.75)
      ..lineTo(w * 0.05, h * 0.35)
      ..lineTo(w * 0.28, h * 0.55)
      ..lineTo(w * 0.5, h * 0.12)
      ..lineTo(w * 0.72, h * 0.55)
      ..lineTo(w * 0.95, h * 0.35)
      ..lineTo(w * 0.95, h * 0.75)
      ..close();
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD54F), Color(0xFFFFA000)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, paint);
    // Base band.
    final band = Paint()..color = const Color(0xFFFF8F00);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.05, h * 0.78, w * 0.9, h * 0.12),
      band,
    );
    // Jewels.
    final jewel = Paint()..color = const Color(0xFF19A77A);
    canvas.drawCircle(Offset(w * 0.5, h * 0.55), w * 0.06, jewel);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Friendly robot head, drawn with widgets (no robot asset exists).
/// Used on the Splash screen, Home welcome card and AI Chat intro,
/// as in the v2 reference.
class RobotAvatar extends StatelessWidget {
  const RobotAvatar({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final eye = size * 0.09;
    return SizedBox(
      width: size,
      height: size * 1.15,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Antenna.
          Positioned(
            top: 0,
            child: Container(
              width: size * 0.04,
              height: size * 0.14,
              color: NexoraColors.brightEmerald,
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: NexoraColors.neonEmerald,
                boxShadow: [
                  BoxShadow(
                    color: NexoraColors.brightEmerald,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          // Head.
          Positioned(
            top: size * 0.16,
            child: Container(
              width: size,
              height: size * 0.82,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE8F0F2), Color(0xFFB9CBD4)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(size * 0.28),
                border: Border.all(
                  color: NexoraColors.brightEmerald,
                  width: 2,
                ),
                boxShadow: AppTheme.glowShadow(blur: 20, opacity: 0.35),
              ),
              child: Stack(
                children: [
                  // Eyes.
                  Positioned(
                    left: size * 0.22,
                    top: size * 0.28,
                    child: _RobotEye(size: eye),
                  ),
                  Positioned(
                    right: size * 0.22,
                    top: size * 0.28,
                    child: _RobotEye(size: eye),
                  ),
                  // Smile.
                  Positioned(
                    left: size * 0.32,
                    right: size * 0.32,
                    bottom: size * 0.18,
                    child: Container(
                      height: size * 0.05,
                      decoration: BoxDecoration(
                        color: NexoraColors.deepNavy,
                        borderRadius: BorderRadius.circular(size * 0.03),
                      ),
                    ),
                  ),
                  // Ears.
                  Positioned(
                    left: -size * 0.04,
                    top: size * 0.32,
                    child: Container(
                      width: size * 0.08,
                      height: size * 0.16,
                      decoration: BoxDecoration(
                        color: NexoraColors.brightEmerald,
                        borderRadius: BorderRadius.circular(size * 0.04),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -size * 0.04,
                    top: size * 0.32,
                    child: Container(
                      width: size * 0.08,
                      height: size * 0.16,
                      decoration: BoxDecoration(
                        color: NexoraColors.brightEmerald,
                        borderRadius: BorderRadius.circular(size * 0.04),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RobotEye extends StatelessWidget {
  const _RobotEye({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 2,
      height: size * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: NexoraColors.deepNavy,
      ),
      alignment: Alignment.center,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: NexoraColors.neonEmerald,
        ),
      ),
    );
  }
}

/// Earth / globe at the bottom of the Splash screen, drawn with
/// CustomPaint: glowing emerald sphere with meridians and land arcs.
class GlobeArt extends StatelessWidget {
  const GlobeArt({super.key, this.height = 110});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _GlobePainter()),
    );
  }
}

class _GlobePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 1.15;
    final r = size.width * 0.42;

    // Glow.
    final glow = Paint()
      ..color = NexoraColors.brightEmerald.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawCircle(Offset(cx, cy), r, glow);

    // Ocean disc.
    final ocean = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF1E5B46), Color(0xFF0B3D2E), Color(0xFF0A2A20)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawCircle(Offset(cx, cy), r, ocean);

    // Meridians + parallels.
    final line = Paint()
      ..color = NexoraColors.neonEmerald.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(Offset(cx, cy), r, line);
    for (final f in [0.55, 0.85]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: r * 2 * f,
          height: r * 2,
        ),
        line,
      );
    }
    for (final dy in [-0.45, 0.0, 0.45]) {
      final halfChord = math.sqrt(1 - dy * dy) * r;
      canvas.drawLine(
        Offset(cx - halfChord, cy + dy * r),
        Offset(cx + halfChord, cy + dy * r),
        line,
      );
    }

    // Land blobs (stylised continents).
    final land = Paint()..color = NexoraColors.brightEmerald;
    canvas.drawCircle(Offset(cx - r * 0.35, cy - r * 0.25), r * 0.20, land);
    canvas.drawCircle(Offset(cx + r * 0.30, cy - r * 0.10), r * 0.16, land);
    canvas.drawCircle(Offset(cx + r * 0.05, cy + r * 0.35), r * 0.22, land);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mountain-lake landscape (16:9), drawn with CustomPaint — the "generated
/// image" shown by the AI Image Generator, matching the v2 reference
/// (snow mountain, pine forest, lake with reflection).
class LandscapeArt extends StatelessWidget {
  const LandscapeArt({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _LandscapePainter()),
    );
  }
}

class _LandscapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky.
    final sky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7EC8F7), Color(0xFFD6EEFF)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.55));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.55), sky);

    // Sun glow.
    final sun = Paint()
      ..color = const Color(0xFFFFF3C4).withValues(alpha: 0.9)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(w * 0.8, h * 0.12), w * 0.05, sun);

    // Far mountain.
    final mountain = Paint()..color = const Color(0xFF5B7FA6);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.52)
        ..lineTo(w * 0.30, h * 0.10)
        ..lineTo(w * 0.62, h * 0.52)
        ..close(),
      mountain,
    );
    // Snow cap.
    final snow = Paint()..color = Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.22, h * 0.24)
        ..lineTo(w * 0.30, h * 0.10)
        ..lineTo(w * 0.38, h * 0.24)
        ..lineTo(w * 0.34, h * 0.21)
        ..lineTo(w * 0.30, h * 0.27)
        ..lineTo(w * 0.26, h * 0.21)
        ..close(),
      snow,
    );

    // Near mountain (right).
    final mountain2 = Paint()..color = const Color(0xFF3E6B8C);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.55, h * 0.52)
        ..lineTo(w * 0.82, h * 0.18)
        ..lineTo(w, h * 0.52)
        ..close(),
      mountain2,
    );

    // Pine forest band.
    final pine = Paint()..color = const Color(0xFF1E6B3A);
    for (var i = 0; i < 14; i++) {
      final x = w * (0.02 + i * 0.07);
      final th = h * (0.06 + (i % 3) * 0.02);
      canvas.drawPath(
        Path()
          ..moveTo(x, h * 0.55)
          ..lineTo(x + w * 0.02, h * 0.55 - th)
          ..lineTo(x + w * 0.04, h * 0.55)
          ..close(),
        pine,
      );
    }

    // Lake with reflection.
    final lake = Paint()
      ..shader = LinearGradient(
        colors: const [Color(0xFF2E86C1), Color(0xFF1A5276)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, h * 0.55, w, h * 0.45));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.55, w, h * 0.45), lake);
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    for (var i = 0; i < 4; i++) {
      final y = h * (0.62 + i * 0.09);
      canvas.drawLine(
        Offset(w * (0.15 + i * 0.05), y),
        Offset(w * (0.55 + i * 0.08), y),
        ripple,
      );
    }
    // Mountain reflection.
    final refl = Paint()..color = const Color(0xFF5B7FA6).withValues(alpha: 0.5);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.18, h * 0.56)
        ..lineTo(w * 0.30, h * 0.78)
        ..lineTo(w * 0.42, h * 0.56)
        ..close(),
      refl,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
