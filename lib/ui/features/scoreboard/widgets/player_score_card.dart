import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/models/player.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/crown_badge.dart';
import '../../../core/widgets/rolling_score.dart';

/// Interactive player card on the live scoreboard.
class PlayerScoreCard extends StatelessWidget {
  const PlayerScoreCard({
    super.key,
    required this.player,
    required this.isLastRoundWinner,
    required this.isCurrentDealer,
    required this.isSelectedWinner,
    required this.isWithdrawn,
    required this.isBlind,
    required this.previewDelta,
    required this.willBeEliminated,
    required this.compact,
    required this.onTapSelectWinner,
    required this.onToggleWithdraw,
    required this.onToggleBlind,
  });

  final Player player;
  final bool isLastRoundWinner;
  final bool isCurrentDealer;
  final bool isSelectedWinner;
  final bool isWithdrawn;
  final bool isBlind;
  final int? previewDelta;
  final bool willBeEliminated;
  final bool compact;
  final VoidCallback onTapSelectWinner;
  final VoidCallback onToggleWithdraw;
  final VoidCallback onToggleBlind;

  bool get _isPenalizedWithdraw =>
      isWithdrawn && (isBlind || isLastRoundWinner);

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final verticalPad = compact ? 9.0 : 13.0;
    final horizontalPad = compact ? 12.0 : 14.0;
    final showOnePointDanger =
        player.isOnePointDanger && (!isWithdrawn || _isPenalizedWithdraw);

    return AnimatedScale(
      scale: isSelectedWinner ? 1.015 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: isWithdrawn ? (_isPenalizedWithdraw ? 0.78 : 0.52) : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isWithdrawn ? null : onTapSelectWinner,
            borderRadius: BorderRadius.circular(18),
            splashColor: colors.goldWash,
            highlightColor: colors.goldWash.withValues(alpha: 0.12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 230),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPad,
                vertical: verticalPad,
              ),
              decoration: BoxDecoration(
                color: isSelectedWinner
                    ? Color.alphaBlend(
                        colors.goldWash,
                        colors.surface,
                      )
                    : colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelectedWinner
                      ? colors.gold
                      : showOnePointDanger || _isPenalizedWithdraw
                          ? colors.coralDanger.withValues(alpha: 0.55)
                          : isBlind
                              ? colors.goldBorder
                              : colors.border,
                  width: isSelectedWinner ? 1.8 : 1.0,
                ),
                boxShadow: isSelectedWinner
                    ? [
                        BoxShadow(
                          color: colors.gold.withValues(alpha: 0.22),
                          blurRadius: 16,
                          spreadRadius: 0.5,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                player.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: compact ? 16 : 18,
                                  fontWeight: FontWeight.w800,
                                  color: isSelectedWinner
                                      ? colors.goldBright
                                      : colors.textPrimary,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            if (isLastRoundWinner) ...[
                              const SizedBox(width: 8),
                              const CrownBadge(size: 14),
                            ],
                            if (isCurrentDealer) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.mintWash,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color:
                                        colors.mintGain.withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.style_rounded,
                                      size: 11,
                                      color: colors.mintGain,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'الفت',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: colors.mintGain,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: compact ? 5 : 7),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _WithdrawToggleChip(
                              isWithdrawn: isWithdrawn,
                              isPenalized: _isPenalizedWithdraw,
                              compact: compact,
                              onTap: onToggleWithdraw,
                            ),
                            _BlindToggleChip(
                              isBlind: isBlind,
                              compact: compact,
                              onTap: onToggleBlind,
                            ),
                            if (isSelectedWinner)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.gold,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'فائز الجولة',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: colors.onGold,
                                  ),
                                ),
                              )
                            else if (showOnePointDanger)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.coralWash,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: colors.coralDanger
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Text(
                                  'آخر نقطة',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.coralDanger,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _DeltaPreviewChip(
                    delta: previewDelta,
                    willBeEliminated: willBeEliminated,
                    compact: compact,
                  ),
                  const SizedBox(width: 8),
                  RollingScore(
                    score: player.score,
                    isWinnerSelected: isSelectedWinner,
                    isDangerOnePoint: showOnePointDanger,
                    compact: compact,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WithdrawToggleChip extends StatelessWidget {
  const _WithdrawToggleChip({
    required this.isWithdrawn,
    required this.isPenalized,
    required this.compact,
    required this.onTap,
  });

  final bool isWithdrawn;
  final bool isPenalized;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final Color bgColor = isPenalized
        ? colors.coralWash
        : isWithdrawn
            ? colors.surfaceElevated
            : colors.background.withValues(alpha: colors.isDark ? 0.55 : 0.9);
    final Color borderColor = isPenalized
        ? colors.coralDanger.withValues(alpha: 0.65)
        : isWithdrawn
            ? colors.textSecondary.withValues(alpha: 0.65)
            : colors.border;
    final Color iconColor = isPenalized
        ? colors.coralDanger
        : isWithdrawn
            ? colors.textPrimary
            : colors.textMuted;
    final Color textColor = isPenalized
        ? colors.coralDanger
        : isWithdrawn
            ? colors.textPrimary
            : colors.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 3 : 4,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isWithdrawn
                  ? Icons.pause_circle_filled_rounded
                  : Icons.logout_rounded,
              size: compact ? 13 : 14,
              color: iconColor,
            ),
            const SizedBox(width: 4),
            Text(
              isPenalized
                  ? 'منسحب (-1)'
                  : isWithdrawn
                      ? 'منسحب'
                      : 'انسحاب',
              style: TextStyle(
                fontSize: compact ? 11 : 11.5,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlindToggleChip extends StatelessWidget {
  const _BlindToggleChip({
    required this.isBlind,
    required this.compact,
    required this.onTap,
  });

  final bool isBlind;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 3 : 4,
        ),
        decoration: BoxDecoration(
          color: isBlind
              ? colors.goldWash
              : colors.background.withValues(alpha: colors.isDark ? 0.55 : 0.9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isBlind ? colors.gold : colors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isBlind
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_off_outlined,
              size: compact ? 13 : 14,
              color: isBlind ? colors.goldBright : colors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              'معتم',
              style: TextStyle(
                fontSize: compact ? 11 : 11.5,
                fontWeight: FontWeight.w700,
                color: isBlind ? colors.goldBright : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeltaPreviewChip extends StatelessWidget {
  const _DeltaPreviewChip({
    required this.delta,
    required this.willBeEliminated,
    required this.compact,
  });

  final int? delta;
  final bool willBeEliminated;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-0.25, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: delta == null
          ? const SizedBox.shrink(key: ValueKey('no_delta'))
          : _buildBadge(delta!, colors),
    );
  }

  Widget _buildBadge(int value, BeedoPalette colors) {
    final bool isGain = value > 0;
    final bool isLoss = value < 0;

    final Color bg = isGain
        ? colors.mintWash
        : isLoss
            ? colors.coralWash
            : colors.surfaceElevated;
    final Color fg = isGain
        ? colors.mintGain
        : isLoss
            ? colors.coralDanger
            : colors.textSecondary;
    final Color border = isGain
        ? colors.mintGain.withValues(alpha: 0.45)
        : isLoss
            ? colors.coralDanger.withValues(alpha: 0.45)
            : colors.border;

    final label = isGain ? '+$value' : '$value';

    return Container(
      key: ValueKey('delta_${value}_$willBeEliminated'),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (willBeEliminated) ...[
            Icon(
              Icons.close_rounded,
              size: 13,
              color: colors.coralDanger,
            ),
            const SizedBox(width: 2),
          ],
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              label,
              style: AppTextStyles.tabularNumber(
                fontSize: compact ? 13.5 : 15,
                fontWeight: FontWeight.w800,
                color: fg,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dimmed row for eliminated players in the `خارج اللعبة` bottom section.
class EliminatedPlayerTile extends StatelessWidget {
  const EliminatedPlayerTile({
    super.key,
    required this.player,
    required this.shouldShake,
    required this.shakeSeq,
  });

  final Player player;
  final bool shouldShake;
  final int shakeSeq;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: colors.isDark ? 0.45 : 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.border.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person_off_rounded,
            size: 18,
            color: colors.textMuted.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              player.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.textMuted,
                decoration: TextDecoration.lineThrough,
                decorationColor: colors.textMuted.withValues(alpha: 0.7),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: colors.background.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.75),
              ),
            ),
            child: Text(
              '0',
              style: AppTextStyles.tabularNumber(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );

    if (!shouldShake) {
      return tile;
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey('elim_shake_${player.id}_$shakeSeq'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      builder: (context, t, child) {
        final offsetX = math.sin(t * math.pi * 5) * (1.0 - t) * 9.0;
        return Transform.translate(
          offset: Offset(offsetX, 0),
          child: child,
        );
      },
      child: tile,
    );
  }
}
