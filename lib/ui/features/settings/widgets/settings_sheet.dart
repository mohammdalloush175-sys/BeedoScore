import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../data/services/app_share_service.dart';
import '../../../../data/services/update_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../match/view_models/match_view_model.dart';

Future<void> showSettingsBottomSheet(
  BuildContext context, {
  required MatchViewModel viewModel,
  AppShareService shareService = const AppShareService(),
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SettingsSheet(
      viewModel: viewModel,
      shareService: shareService,
    ),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({
    required this.viewModel,
    required this.shareService,
  });

  final MatchViewModel viewModel;
  final AppShareService shareService;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _isSharing = false;

  Future<void> _handleShareApp() async {
    if (_isSharing) return;
    HapticFeedback.mediumImpact();
    setState(() => _isSharing = true);

    final result = await widget.shareService.shareApp();
    if (!mounted) return;
    setState(() => _isSharing = false);

    if (result == ShareAppResult.copiedLinkFallback) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم نسخ رابط التطبيق للمشاركة'),
          duration: Duration(seconds: 2),
        ),
      );
    } else if (result == ShareAppResult.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّرت مشاركة التطبيق حالياً، حاول مرة أخرى'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleOpenDeveloperApps() async {
    HapticFeedback.lightImpact();
    final opened = await widget.shareService.openDeveloperApps();
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر فتح الرابط حالياً'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleCheckUpdates() async {
    HapticFeedback.lightImpact();
    await widget.viewModel.checkForUpdates(silent: false);
  }

  Future<void> _handleOpenUpdatePage() async {
    HapticFeedback.mediumImpact();
    final opened = await widget.viewModel.openUpdatePage();
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر فتح صفحة التحديث حالياً'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final colors = context.beedoColors;
        final isDark = widget.viewModel.isDarkMode;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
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
                    Icon(
                      Icons.settings_rounded,
                      color: colors.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'الإعدادات',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.goldBright,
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
                const SizedBox(height: 12),

                // Theme Toggle (Dark / Light)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            size: 19,
                            color: colors.gold,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'المظهر',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ThemeOptionButton(
                              label: 'الوضع الليلي',
                              icon: Icons.dark_mode_rounded,
                              selected: isDark,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                widget.viewModel.setDarkMode(true);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ThemeOptionButton(
                              label: 'الوضع النهاري',
                              icon: Icons.light_mode_rounded,
                              selected: !isDark,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                widget.viewModel.setDarkMode(false);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // App Updates Card
                _UpdatesSectionCard(
                  viewModel: widget.viewModel,
                  onCheckUpdates: _handleCheckUpdates,
                  onOpenUpdatePage: _handleOpenUpdatePage,
                ),
                const SizedBox(height: 10),

                // Share App (APK on Android / Download link on iOS & Web)
                _SettingsActionTile(
                  icon: Icons.share_rounded,
                  title: 'مشاركة التطبيق',
                  subtitle: widget.shareService.supportsApkShare
                      ? 'مشاركة ملف التطبيق (APK) مع الأصدقاء'
                      : 'مشاركة رابط تحميل التطبيق مع الأصدقاء',
                  isLoading: _isSharing,
                  onTap: _handleShareApp,
                ),
                const SizedBox(height: 10),

                // Other Apps by Developer
                _SettingsActionTile(
                  icon: Icons.apps_rounded,
                  title: 'تطبيقات أخرى من تطويري',
                  subtitle: 'mohammd-apps.web.app/apps',
                  trailingIcon: Icons.open_in_new_rounded,
                  onTap: _handleOpenDeveloperApps,
                ),

                const SizedBox(height: 18),
                Divider(height: 1, color: colors.border),
                const SizedBox(height: 14),

                // Developer Credit
                Center(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.goldWash,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: colors.goldBorder),
                      ),
                      child: Text(
                        'Developed by Mohammd Alloush',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.goldBright,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UpdatesSectionCard extends StatelessWidget {
  const _UpdatesSectionCard({
    required this.viewModel,
    required this.onCheckUpdates,
    required this.onOpenUpdatePage,
  });

  final MatchViewModel viewModel;
  final VoidCallback onCheckUpdates;
  final VoidCallback onOpenUpdatePage;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    final result = viewModel.updateResult;
    final isChecking = viewModel.isCheckingForUpdate;
    final hasUpdate = viewModel.hasUpdateAvailable;
    final currentVersion = viewModel.currentVersion.versionName;
    final remote = result?.remoteInfo;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasUpdate
            ? Color.alphaBlend(colors.goldWash, colors.background)
            : colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasUpdate ? colors.gold : colors.border,
          width: hasUpdate ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: hasUpdate ? colors.gold : colors.goldWash,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.goldBorder),
                ),
                child: Icon(
                  hasUpdate
                      ? Icons.system_update_rounded
                      : Icons.update_rounded,
                  size: 20,
                  color: hasUpdate ? colors.onGold : colors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'التحديثات',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceElevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: colors.border),
                            ),
                            child: Text(
                              'v$currentVersion',
                              style: AppTextStyles.tabularNumber(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusSubtitle(result, isChecking),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _statusColor(result, isChecking, colors),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isChecking)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: colors.gold,
                  ),
                )
              else
                TextButton(
                  onPressed: onCheckUpdates,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.goldBright,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'تحقق الآن',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          if (hasUpdate && remote != null) ...[
            const SizedBox(height: 12),
            if (remote.releaseNotes.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  remote.releaseNotes,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              height: 44,
              child: FilledButton.icon(
                onPressed: onOpenUpdatePage,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.gold,
                  foregroundColor: colors.onGold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.download_rounded, size: 19),
                label: Text(
                  'تحديث من تطبيقات محمد (v${remote.versionName})',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _statusSubtitle(UpdateCheckResult? result, bool isChecking) {
    if (isChecking) return 'جارٍ التحقق من وجود تحديث...';
    if (result == null) return 'تحقق من توفر نسخة أحدث';
    return switch (result.status) {
      UpdateCheckStatus.updateAvailable =>
        'يتوفر تحديث جديد (v${result.remoteInfo?.versionName ?? ''})',
      UpdateCheckStatus.upToDate => 'أنت تستخدم أحدث إصدار',
      UpdateCheckStatus.error => 'تعذّر التحقق الآن، تأكد من الاتصال بالإنترنت',
      UpdateCheckStatus.checking => 'جارٍ التحقق من وجود تحديث...',
      UpdateCheckStatus.idle => 'تحقق من توفر نسخة أحدث',
    };
  }

  Color _statusColor(
    UpdateCheckResult? result,
    bool isChecking,
    BeedoPalette colors,
  ) {
    if (isChecking || result == null) return colors.textSecondary;
    return switch (result.status) {
      UpdateCheckStatus.updateAvailable => colors.goldBright,
      UpdateCheckStatus.upToDate => colors.mintGain,
      UpdateCheckStatus.error => colors.coralDanger,
      UpdateCheckStatus.checking || UpdateCheckStatus.idle =>
        colors.textSecondary,
    };
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? colors.gold : colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? colors.gold : colors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? colors.onGold : colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? colors.onGold : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingIcon = Icons.chevron_left_rounded,
    this.isLoading = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.goldWash,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.goldBorder),
                ),
                child: Icon(icon, size: 20, color: colors.gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: colors.gold,
                  ),
                )
              else
                Icon(
                  trailingIcon,
                  size: 20,
                  color: colors.textMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
