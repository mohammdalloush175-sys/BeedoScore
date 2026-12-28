import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Compact warm-gold crown badge indicating the previous round's winner
/// (visual reminder of eligibility to double ×2).
class CrownBadge extends StatelessWidget {
  const CrownBadge({
    super.key,
    this.size = 16,
    this.showLabel = false,
  });

  final double size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: showLabel ? 8 : 6,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: colors.goldWash,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.goldBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size(size, size * 0.78),
            painter: _CrownPainter(color: colors.gold),
          ),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              'فائز الدق السابق',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.goldBright,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.08, size.height * 0.25)
      ..lineTo(size.width * 0.34, size.height * 0.58)
      ..lineTo(size.width * 0.5, size.height * 0.05)
      ..lineTo(size.width * 0.66, size.height * 0.58)
      ..lineTo(size.width * 0.92, size.height * 0.25)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CrownPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Decorative card + crown emblem for the Setup screen and Winner dialog.
class BeedoEmblem extends StatelessWidget {
  const BeedoEmblem({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.emblemGradientTop,
            colors.emblemGradientBottom,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: colors.goldBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: colors.gold.withValues(alpha: 0.22),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.52, size * 0.42),
          painter: const _CrownPainter(color: Color(0xFFD4AF37)),
        ),
      ),
    );
  }
}
