import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animated score pill using tabular figures and a smooth rolling number
/// transition. Adds a subtle coral-red pulsing border/glow when score == 1.
class RollingScore extends StatefulWidget {
  const RollingScore({
    super.key,
    required this.score,
    required this.isWinnerSelected,
    required this.isDangerOnePoint,
    this.compact = false,
  });

  final int score;
  final bool isWinnerSelected;
  final bool isDangerOnePoint;
  final bool compact;

  @override
  State<RollingScore> createState() => _RollingScoreState();
}

class _RollingScoreState extends State<RollingScore>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late int _previousScore;

  @override
  void initState() {
    super.initState();
    _previousScore = widget.score;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.isDangerOnePoint) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant RollingScore oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _previousScore = oldWidget.score;
    }
    if (widget.isDangerOnePoint && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isDangerOnePoint && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final fontSize = widget.compact ? 24.0 : 30.0;
    final minWidth = widget.compact ? 54.0 : 62.0;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulse = widget.isDangerOnePoint ? _pulseController.value : 0.0;
        final borderColor = widget.isDangerOnePoint
            ? Color.lerp(
                colors.coralDanger.withValues(alpha: 0.45),
                colors.coralDanger,
                pulse,
              )!
            : widget.isWinnerSelected
                ? colors.goldBorder
                : colors.border;

        final backgroundColor = widget.isDangerOnePoint
            ? colors.coralDanger.withValues(alpha: 0.10 + pulse * 0.12)
            : widget.isWinnerSelected
                ? colors.goldWash
                : colors.background.withValues(alpha: colors.isDark ? 0.6 : 0.9);

        return Container(
          constraints: BoxConstraints(minWidth: minWidth),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 10 : 12,
            vertical: widget.compact ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: widget.isDangerOnePoint ? 1.5 : 1.0,
            ),
            boxShadow: widget.isDangerOnePoint
                ? [
                    BoxShadow(
                      color: colors.coralDanger
                          .withValues(alpha: 0.12 + pulse * 0.22),
                      blurRadius: 10 + pulse * 6,
                      spreadRadius: 0.5,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: _previousScore.toDouble(),
          end: widget.score.toDouble(),
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          final textColor = widget.isDangerOnePoint
              ? colors.coralDanger
              : widget.isWinnerSelected
                  ? colors.goldBright
                  : colors.textPrimary;

          return Text(
            animatedValue.round().toString(),
            textAlign: TextAlign.center,
            style: AppTextStyles.tabularNumber(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.15,
            ),
          );
        },
      ),
    );
  }
}
