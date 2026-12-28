import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/match_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confetti_overlay.dart';
import '../../../core/widgets/crown_badge.dart';

/// Victory celebration overlay (`انتهت اللعبة`) displayed when 1 player remains.
class WinnerOverlay extends StatelessWidget {
  const WinnerOverlay({
    super.key,
    required this.match,
    required this.onPlayAgainSamePlayers,
    required this.onNewSession,
    required this.onUndoLastRound,
  });

  final MatchState match;
  final VoidCallback onPlayAgainSamePlayers;
  final VoidCallback onNewSession;
  final VoidCallback onUndoLastRound;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final champion = match.champion;

    return Positioned.fill(
      child: Container(
        color: colors.background.withValues(alpha: colors.isDark ? 0.88 : 0.84),
        child: Stack(
          children: [
            const ConfettiOverlay(),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: colors.gold, width: 1.6),
                      boxShadow: [
                        BoxShadow(
                          color: colors.gold.withValues(alpha: 0.28),
                          blurRadius: 28,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BeedoEmblem(size: 72),
                        const SizedBox(height: 16),
                        Text(
                          'انتهت اللعبة',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          champion?.name ?? '—',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: colors.goldBright,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _StatPill(
                              label: 'إجمالي الجولات',
                              value: '${match.rounds.length}',
                            ),
                            const SizedBox(width: 10),
                            _StatPill(
                              label: 'النقاط النهائية',
                              value: '${champion?.score ?? 0}',
                              highlightGold: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              onPlayAgainSamePlayers();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.gold,
                              foregroundColor: colors.onGold,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text(
                              'لعبة جديدة بنفس اللاعبين',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              onNewSession();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.textPrimary,
                              side: BorderSide(color: colors.border),
                              backgroundColor: colors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.groups_rounded, size: 20),
                            label: const Text(
                              'جلسة جديدة',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: TextButton.icon(
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              onUndoLastRound();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: colors.textSecondary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.undo_rounded, size: 19),
                            label: const Text(
                              'تراجع عن آخر جولة',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.highlightGold = false,
  });

  final String label;
  final String value;
  final bool highlightGold;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlightGold ? colors.goldBorder : colors.border,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.tabularNumber(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: highlightGold ? colors.goldBright : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
