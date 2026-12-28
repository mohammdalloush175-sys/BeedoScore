import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight custom-painter confetti burst for the Winner celebration screen.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  static const _palette = [
    Color(0xFFD4AF37),
    Color(0xFFE7C75A),
    Color(0xFF4ADE80),
    Color(0xFFF5F1E3),
    Color(0xFF34D399),
  ];

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    _particles = List.generate(52, (i) {
      final angle = -math.pi * 0.15 - rng.nextDouble() * math.pi * 0.7;
      final speed = 180 + rng.nextDouble() * 320;
      return _ConfettiParticle(
        startXFraction: 0.2 + rng.nextDouble() * 0.6,
        vx: math.cos(angle) * speed * (rng.nextBool() ? 1 : -1) * 0.75,
        vy: -140 - rng.nextDouble() * 260,
        size: 5 + rng.nextDouble() * 6,
        rotation: rng.nextDouble() * math.pi * 2,
        rotationSpeed: (rng.nextDouble() - 0.5) * 9,
        color: _palette[i % _palette.length],
        isCircle: i % 4 == 0,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isCompleted) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              particles: _particles,
              progress: _controller.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.startXFraction,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });

  final double startXFraction;
  final double vx;
  final double vy;
  final double size;
  final double rotation;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2.6;
    const gravity = 460.0;
    final opacity = (1.0 - ((progress - 0.65).clamp(0.0, 0.35) / 0.35))
        .clamp(0.0, 1.0);

    for (final p in particles) {
      final x = size.width * p.startXFraction + p.vx * t * 0.55;
      final y = size.height * 0.26 + p.vy * t + 0.5 * gravity * t * t;
      if (y > size.height + 24) continue;

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity * 0.9)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + p.rotationSpeed * t);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.4,
              height: p.size * 0.68,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
