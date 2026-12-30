import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/crown_badge.dart';
import '../../match/view_models/match_view_model.dart';
import '../../scoreboard/widgets/rules_sheet.dart';
import '../../settings/widgets/settings_sheet.dart';

/// Setup screen (إعداد الجلسة): manage players, reorder, set starting score, and start match.
class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.viewModel,
  });

  final MatchViewModel viewModel;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _handleAddPlayer() {
    final added = widget.viewModel.addDraftPlayer(_nameController.text);
    if (added) {
      HapticFeedback.lightImpact();
      _nameController.clear();
      _nameFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final colors = context.beedoColors;
        final players = widget.viewModel.draftPlayers;
        final canStart = widget.viewModel.canStartMatch;

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  children: [
                    _buildHeader(context, colors),
                    if (widget.viewModel.shouldShowUpdateBanner)
                      _buildUpdateBanner(colors),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: _buildAddPlayerRow(colors),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.style_rounded,
                              size: 16,
                              color: colors.mintGain,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'أدخل اللاعبين بالترتيب كما هم جالسون (باتجاه اليمين) لحساب دور الفت تلقائياً.',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Text(
                            'اللاعبون',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textSecondary,
                                ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceElevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: colors.border),
                            ),
                            child: Text(
                              '${players.length}',
                              style: AppTextStyles.tabularNumber(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: players.length >= 2
                                    ? colors.goldBright
                                    : colors.textMuted,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (players.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                widget.viewModel.clearAllDraftPlayers();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: colors.coralDanger,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(
                                Icons.delete_sweep_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'مسح الكل',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: players.isEmpty
                          ? _buildEmptyState(context, colors)
                          : _buildPlayersList(players, colors),
                    ),
                    _buildBottomPanel(context, colors, canStart),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, BeedoPalette colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          const BeedoEmblem(size: 50),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'بيدو',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.goldBright,
                        height: 1.1,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'إعداد الجلسة • حاسبة النقاط',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'قوانين بيدو',
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                showRulesBottomSheet(context);
              },
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.border),
                ),
                child: Center(
                  child: Text(
                    '؟',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: colors.goldBright,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'الإعدادات',
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                showSettingsBottomSheet(
                  context,
                  viewModel: widget.viewModel,
                );
              },
              borderRadius: BorderRadius.circular(999),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.border),
                    ),
                    child: Icon(
                      Icons.settings_rounded,
                      size: 20,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (widget.viewModel.hasUpdateAvailable)
                    Positioned(
                      top: -1,
                      left: -1,
                      child: Container(
                        width: 11,
                        height: 11,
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
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateBanner(BeedoPalette colors) {
    final versionName =
        widget.viewModel.updateResult?.remoteInfo?.versionName ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Color.alphaBlend(colors.goldWash, colors.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.goldBorder),
        ),
        child: Row(
          children: [
            Icon(
              Icons.system_update_rounded,
              size: 19,
              color: colors.gold,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'يتوفر تحديث جديد (v$versionName)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                widget.viewModel.openUpdatePage();
              },
              style: TextButton.styleFrom(
                foregroundColor: colors.goldBright,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'تحديث',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                widget.viewModel.dismissUpdateBanner();
              },
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddPlayerRow(BeedoPalette colors) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleAddPlayer(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'اكتب اسم اللاعب...',
              prefixIcon: Icon(
                Icons.person_add_alt_1_rounded,
                color: colors.textMuted,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 52,
          width: 56,
          child: FilledButton(
            onPressed: _handleAddPlayer,
            style: FilledButton.styleFrom(
              backgroundColor: colors.gold,
              foregroundColor: colors.onGold,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Icon(Icons.add_rounded, size: 28),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, BeedoPalette colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: colors.isDark ? 0.65 : 1.0),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.groups_rounded,
                size: 44,
                color: colors.gold.withValues(alpha: 0.8),
              ),
              const SizedBox(height: 12),
              Text(
                'أضف اللاعبين للبدء',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'أضف لاعبين على الأقل، ويمكنك سحب الأسماء لترتيب الجلسة كما تحب.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                      height: 1.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayersList(List<String> players, BeedoPalette colors) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      itemCount: players.length,
      buildDefaultDragHandles: false,
      onReorderItem: (oldIndex, newIndex) {
        HapticFeedback.lightImpact();
        widget.viewModel.reorderDraftPlayers(oldIndex, newIndex);
      },
      proxyDecorator: (child, index, animation) {
        return Material(
          color: Colors.transparent,
          elevation: 8,
          shadowColor: Colors.black38,
          borderRadius: BorderRadius.circular(14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.gold, width: 1.5),
            ),
            child: child,
          ),
        );
      },
      itemBuilder: (context, index) {
        final name = players[index];
        final isStartingDealer = index == widget.viewModel.initialDealerIndex;
        return Padding(
          key: ValueKey('draft_player_${index}_$name'),
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isStartingDealer
                    ? colors.mintGain.withValues(alpha: 0.55)
                    : colors.border,
              ),
            ),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Icon(
                      Icons.drag_handle_rounded,
                      color: colors.textMuted,
                      size: 22,
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.border),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: AppTextStyles.tabularNumber(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.goldBright,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Tooltip(
                  message: 'بدء الفت من هذا اللاعب',
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.viewModel.setInitialDealerIndex(index);
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isStartingDealer
                            ? colors.mintWash
                            : colors.background.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isStartingDealer
                              ? colors.mintGain.withValues(alpha: 0.65)
                              : colors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.style_rounded,
                            size: 13,
                            color: isStartingDealer
                                ? colors.mintGain
                                : colors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'يبدأ الفت',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isStartingDealer
                                  ? colors.mintGain
                                  : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    widget.viewModel.removeDraftPlayerAt(index);
                  },
                  tooltip: 'حذف اللاعب',
                  icon: Icon(
                    Icons.close_rounded,
                    color: colors.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomPanel(
    BuildContext context,
    BeedoPalette colors,
    bool canStart,
  ) {
    final score = widget.viewModel.startingScore;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.stars_rounded,
                color: colors.gold,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'نقاط البداية لكل لاعب',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      onTap: score > 1
                          ? () {
                              HapticFeedback.lightImpact();
                              widget.viewModel.decrementStartingScore();
                            }
                          : null,
                    ),
                    SizedBox(
                      width: 46,
                      child: Text(
                        '$score',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.tabularNumber(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: colors.goldBright,
                        ),
                      ),
                    ),
                    _StepperButton(
                      icon: Icons.add_rounded,
                      onTap: score < 100
                          ? () {
                              HapticFeedback.lightImpact();
                              widget.viewModel.incrementStartingScore();
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: canStart
                  ? () {
                      HapticFeedback.mediumImpact();
                      widget.viewModel.startMatch();
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: colors.gold,
                disabledBackgroundColor: colors.surfaceElevated,
                foregroundColor: colors.onGold,
                disabledForegroundColor: colors.textMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 24),
              label: Text(
                canStart ? 'ابدأ اللعبة' : 'أضف لاعبين على الأقل للبدء',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(
          icon,
          size: 20,
          color: onTap != null ? colors.textPrimary : colors.textMuted,
        ),
      ),
    );
  }
}
