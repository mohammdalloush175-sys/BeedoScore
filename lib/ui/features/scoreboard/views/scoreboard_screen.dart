import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/match_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../match/view_models/match_view_model.dart';
import '../../settings/widgets/settings_sheet.dart';
import '../../winner/views/winner_dialog.dart';
import '../widgets/history_sheet.dart';
import '../widgets/player_score_card.dart';
import '../widgets/rules_sheet.dart';

/// Live Scoreboard screen (`لوحة اللعب`) — 100% tap-based, single-hand friendly.
class ScoreboardScreen extends StatelessWidget {
  const ScoreboardScreen({
    super.key,
    required this.viewModel,
  });

  final MatchViewModel viewModel;

  Future<void> _confirmExitSession(BuildContext context) async {
    HapticFeedback.lightImpact();
    final colors = context.beedoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text(
              'بدء جلسة جديدة؟',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            content: Text(
              'سيتم إغلاق المباراة الحالية والعودة إلى شاشة إعداد اللاعبين.',
              style: TextStyle(color: colors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.gold,
                  foregroundColor: colors.onGold,
                ),
                child: const Text(
                  'جلسة جديدة',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true) {
      await viewModel.exitToNewSession();
    }
  }

  Future<void> _handleConfirmRound() async {
    await viewModel.confirmRound();
    HapticFeedback.heavyImpact();
  }

  Future<void> _showDealerPicker(
    BuildContext context,
    MatchState match,
  ) async {
    HapticFeedback.lightImpact();
    final colors = context.beedoColors;
    final activePlayers = match.activePlayers;
    final currentDealerId = match.currentDealer?.id;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(Icons.style_rounded, color: colors.mintGain, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'بدء الفت من لاعب محدد',
                        style:
                            Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'اختر اللاعب الذي عليه الفت في الجولة الحالية وسيتحرك الدور بعده تلقائياً حسب الترتيب.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: colors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                for (final player in activePlayers) ...[
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await viewModel.setCurrentDealer(player.id);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: player.id == currentDealerId
                              ? colors.mintWash
                              : colors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: player.id == currentDealerId
                                ? colors.mintGain.withValues(alpha: 0.65)
                                : colors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.style_rounded,
                              size: 18,
                              color: player.id == currentDealerId
                                  ? colors.mintGain
                                  : colors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                player.name,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            if (player.id == currentDealerId)
                              Text(
                                'عليه الفت حالياً',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: colors.mintGain,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final colors = context.beedoColors;
        final match = viewModel.activeMatch;
        if (match == null) {
          return const SizedBox.shrink();
        }

        final activePlayers = match.activePlayers;
        final eliminatedPlayers = match.eliminatedPlayers;
        final isCompact = activePlayers.length > 5;
        final preview = viewModel.currentPreview;
        final showPreviewDeltas = preview != null &&
            preview.isValid &&
            viewModel.selectedWinnerId != null;

        return Scaffold(
          backgroundColor: colors.background,
          body: Stack(
            children: [
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Column(
                      children: [
                        _buildTopBar(context, colors, match),
                        if (match.currentDealer != null && !match.isMatchOver)
                          _buildDealerBar(context, colors, match),
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.fromLTRB(
                              14,
                              4,
                              14,
                              isCompact ? 12 : 16,
                            ),
                            children: [
                              for (final player in activePlayers)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: isCompact ? 7 : 10,
                                  ),
                                  child: PlayerScoreCard(
                                    key: ValueKey('active_${player.id}'),
                                    player: player,
                                    isLastRoundWinner:
                                        match.lastRoundWinnerId == player.id,
                                    isCurrentDealer:
                                        match.currentDealer?.id == player.id,
                                    isSelectedWinner:
                                        viewModel.selectedWinnerId == player.id,
                                    isWithdrawn: viewModel.withdrawnIds
                                        .contains(player.id),
                                    isBlind: viewModel.blindIds
                                        .contains(player.id),
                                    previewDelta: showPreviewDeltas
                                        ? preview.deltas[player.id]
                                        : null,
                                    willBeEliminated: showPreviewDeltas &&
                                        preview.willBeEliminatedIds
                                            .contains(player.id),
                                    compact: isCompact,
                                    onTapSelectWinner: () {
                                      HapticFeedback.lightImpact();
                                      viewModel.toggleSelectWinner(player.id);
                                    },
                                    onToggleWithdraw: () {
                                      HapticFeedback.lightImpact();
                                      viewModel.toggleWithdraw(player.id);
                                    },
                                    onToggleBlind: () {
                                      HapticFeedback.lightImpact();
                                      viewModel.toggleBlind(player.id);
                                    },
                                  ),
                                ),
                              if (eliminatedPlayers.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(color: colors.border),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        'خارج اللعبة (${eliminatedPlayers.length})',
                                        style: AppTextStyles.tabularNumber(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(color: colors.border),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                for (final player in eliminatedPlayers)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: EliminatedPlayerTile(
                                      key: ValueKey('elim_${player.id}'),
                                      player: player,
                                      shouldShake: viewModel
                                          .recentlyEliminatedIds
                                          .contains(player.id),
                                      shakeSeq: viewModel.eliminationEventSeq,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                        _buildBottomActionBar(colors),
                      ],
                    ),
                  ),
                ),
              ),
              if (match.isMatchOver)
                WinnerOverlay(
                  match: match,
                  onPlayAgainSamePlayers: () =>
                      viewModel.playAgainSamePlayers(),
                  onNewSession: () => viewModel.exitToNewSession(),
                  onUndoLastRound: () => viewModel.undoLastRound(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDealerBar(
    BuildContext context,
    BeedoPalette colors,
    MatchState match,
  ) {
    final dealer = match.currentDealer!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDealerPicker(context, match),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.mintGain.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.style_rounded,
                  size: 16,
                  color: colors.mintGain,
                ),
                const SizedBox(width: 7),
                Text(
                  'الفت على:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dealer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: colors.mintGain,
                    ),
                  ),
                ),
                Text(
                  'تغيير',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 16,
                  color: colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    BeedoPalette colors,
    MatchState match,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.goldBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.layers_rounded,
                  size: 16,
                  color: colors.gold,
                ),
                const SizedBox(width: 5),
                Text(
                  'الجولة ${match.currentRoundNumber}',
                  style: AppTextStyles.tabularNumber(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: colors.goldBright,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _TopIconButton(
            tooltip: 'جلسة جديدة',
            icon: Icons.groups_rounded,
            onTap: () => _confirmExitSession(context),
          ),
          const Spacer(),
          _UndoActionButton(
            enabled: match.canUndo,
            onTap: match.canUndo
                ? () {
                    HapticFeedback.mediumImpact();
                    viewModel.undoLastRound();
                  }
                : null,
          ),
          const SizedBox(width: 5),
          _TopIconButton(
            tooltip: 'سجل الجولات',
            icon: Icons.history_rounded,
            badgeCount: match.rounds.length,
            onTap: () {
              HapticFeedback.lightImpact();
              showHistoryBottomSheet(context, match: match);
            },
          ),
          const SizedBox(width: 5),
          Tooltip(
            message: 'قوانين بيدو',
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                showRulesBottomSheet(context);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Center(
                  child: Text(
                    '؟',
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: colors.goldBright,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          _TopIconButton(
            tooltip: 'الإعدادات',
            icon: Icons.settings_rounded,
            showDot: viewModel.hasUpdateAvailable,
            onTap: () {
              HapticFeedback.lightImpact();
              showSettingsBottomSheet(context, viewModel: viewModel);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BeedoPalette colors) {
    final isDoubled = viewModel.isDoubled;
    final canConfirm = viewModel.canConfirmRound;
    final hint = viewModel.validationHint;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: isDoubled
            ? Color.alphaBlend(
                colors.goldWash,
                colors.surface,
              )
            : colors.surface,
        border: Border(
          top: BorderSide(
            color: isDoubled ? colors.gold : colors.border,
            width: isDoubled ? 1.6 : 1.0,
          ),
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: isDoubled
            ? [
                BoxShadow(
                  color: colors.gold.withValues(alpha: 0.2),
                  blurRadius: 18,
                  offset: const Offset(0, -4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: hint != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.coralWash,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: colors.coralDanger.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: colors.coralDanger,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            hint,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: colors.coralDanger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 54,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        viewModel.toggleDouble();
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: isDoubled ? colors.gold : colors.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDoubled ? colors.gold : colors.border,
                            width: isDoubled ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 20,
                              color: isDoubled ? colors.onGold : colors.gold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'دبل ×2',
                              style: AppTextStyles.tabularNumber(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: isDoubled
                                    ? colors.onGold
                                    : colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: canConfirm ? _handleConfirmRound : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.gold,
                      disabledBackgroundColor: colors.surfaceElevated,
                      foregroundColor: colors.onGold,
                      disabledForegroundColor: colors.textMuted,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 22),
                    label: const Text(
                      'اعتماد الجولة',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UndoActionButton extends StatelessWidget {
  const _UndoActionButton({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return Tooltip(
      message: 'تراجع عن آخر جولة',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: enabled
                  ? colors.border
                  : colors.border.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.undo_rounded,
                size: 17,
                color: enabled ? colors.textPrimary : colors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                'تراجع',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: enabled ? colors.textPrimary : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
    this.showDot = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Icon(icon, size: 19, color: colors.textPrimary),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -4,
                left: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: colors.gold,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTextStyles.tabularNumber(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: colors.onGold,
                    ),
                  ),
                ),
              )
            else if (showDot)
              Positioned(
                top: -2,
                left: -2,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.gold,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.background,
                      width: 2,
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
