import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

Future<void> showRulesBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _RulesSheet(),
  );
}

class _RulesSheet extends StatelessWidget {
  const _RulesSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;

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
                  Icons.menu_book_rounded,
                  color: colors.gold,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  'قوانين بيدو',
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
            const SizedBox(height: 10),
            _RuleCard(
              icon: Icons.style_rounded,
              title: 'الفت',
              body: '10 ورقات لكل لاعب، واللي بفت ما بياخد ورقة زيادة.',
              accentColor: colors.gold,
            ),
            const SizedBox(height: 10),
            _RuleCard(
              icon: Icons.auto_awesome_rounded,
              title: 'المصفي',
              body:
                  'اللاعب اللي معه 10 ورقات تارسات كلهم راكبين وضايلو الورقة الـ 11 لينزل ورقه كامل مكمل بدون ورقة زيادة (ينزل 11 ورقة).',
              accentColor: colors.gold,
            ),
            const SizedBox(height: 10),
            _RuleCard(
              icon: Icons.bolt_rounded,
              title: 'شروط التدبيل (×2)',
              body:
                  'يحق التدبيل لـ (1) فائز الدق اللي قبله، أو (2) اللي بده يسحب نوع الجوكر، أو (3) اللي بيقول "أنا معتم" قبل ما يفتح ورقه.',
              accentColor: colors.gold,
            ),
            const SizedBox(height: 10),
            _RuleCard(
              icon: Icons.visibility_off_rounded,
              title: 'انسحاب المعتم وفائز الدق السابق',
              body:
                  'إذا انسحب اللاعب المعتم أو فائز الدق السابق يخسر نقطة واحدة (-1) تذهب لفائز الجولة الحالية حتى لو كانت الجولة مدبّلة ×2. كما أن من يسحب من السحابة يحق له التدبيل ولا يحق له الانسحاب.',
              accentColor: colors.coralDanger,
            ),
            const SizedBox(height: 10),
            _RuleCard(
              icon: Icons.warning_amber_rounded,
              title: 'النقطة الأخيرة',
              body:
                  'إذا لاعب معه نقطة واحدة وخسر دق مدبّل، الفائز بياخد منه نقطة واحدة فقط ويخرج اللاعب من اللعبة.',
              accentColor: colors.coralDanger,
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.beedoColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accentColor.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, size: 18, color: accentColor),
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
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
