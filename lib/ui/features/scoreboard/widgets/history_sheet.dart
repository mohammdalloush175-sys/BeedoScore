import 'package:flutter/material.dart';

import '../../../../domain/models/match_state.dart';
import '../../../../domain/models/round_record.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/crown_badge.dart';

Future<void> showHistoryBottomSheet(
  BuildContext context, {
  required MatchState match,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _HistorySheet(match: match),
  );
}

class _HistorySheet extends StatelessWidget {
  const _HistorySheet({required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final reversedRounds = match.rounds.reversed.toList(growable: false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: colors.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'سجل الجولات',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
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
                        '${reversedRounds.length}',
                        style: AppTextStyles.tabularNumber(
                          fontSize: 13,
                          color: colors.goldBright,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.border),
              Expanded(
                child: reversedRounds.isEmpty
                    ? Center(
                        child: Text(
                          'لم تُسجّل أي جولة بعد',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: reversedRounds.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          return _RoundHistoryCard(
                            match: match,
                            record: reversedRounds[index],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoundHistoryCard extends StatelessWidget {
  const _RoundHistoryCard({
    required this.match,
    required this.record,
  });

  final MatchState match;
  final RoundRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final winnerName = match.playerById(record.winnerId)?.name ?? '—';
    final dealerName =
        record.dealerId != null ? match.playerById(record.dealerId!)?.name : null;
    final withdrawnLabels = record.withdrawnIds.map((id) {
      final name = match.playerById(id)?.name ?? id;
      final penalized = record.penalizedWithdrawnIds.contains(id);
      return penalized ? '$name (-1)' : name;
    }).toList(growable: false);
    final blindNames = record.blindIds
        .map((id) => match.playerById(id)?.name ?? id)
        .toList(growable: false);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: record.isDoubled ? colors.goldBorder : colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'الجولة ${record.roundNumber}',
                  style: AppTextStyles.tabularNumber(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (record.isDoubled) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.goldWash,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.goldBorder),
                  ),
                  child: Text(
                    'دبل ×2',
                    style: AppTextStyles.tabularNumber(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: colors.goldBright,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              const CrownBadge(size: 12),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  winnerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: colors.goldBright,
                  ),
                ),
              ),
            ],
          ),
          if (dealerName != null) ...[
            const SizedBox(height: 8),
            Text(
              'الفت: $dealerName',
              style: TextStyle(
                fontSize: 12.5,
                color: colors.mintGain,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (withdrawnLabels.isNotEmpty) ...[
            SizedBox(height: dealerName != null ? 4 : 8),
            Text(
              'انسحاب: ${withdrawnLabels.join('، ')}',
              style: TextStyle(
                fontSize: 12.5,
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (blindNames.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'معتم: ${blindNames.join('، ')}',
              style: TextStyle(
                fontSize: 12.5,
                color: colors.goldBright,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final player in match.players)
                if (record.deltas.containsKey(player.id))
                  _HistoryDeltaChip(
                    name: player.name,
                    delta: record.deltas[player.id]!,
                    eliminated:
                        record.eliminatedInRoundIds.contains(player.id),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryDeltaChip extends StatelessWidget {
  const _HistoryDeltaChip({
    required this.name,
    required this.delta,
    required this.eliminated,
  });

  final String name;
  final int delta;
  final bool eliminated;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final bool isGain = delta > 0;
    final bool isLoss = delta < 0;
    final Color fg = isGain
        ? colors.mintGain
        : isLoss
            ? colors.coralDanger
            : colors.textSecondary;
    final Color bg = isGain
        ? colors.mintWash
        : isLoss
            ? colors.coralWash
            : colors.surfaceElevated;

    final formattedDelta = isGain ? '+$delta' : '$delta';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              formattedDelta,
              style: AppTextStyles.tabularNumber(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
          if (eliminated) ...[
            const SizedBox(width: 5),
            Text(
              '• خرج',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.coralDanger,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
