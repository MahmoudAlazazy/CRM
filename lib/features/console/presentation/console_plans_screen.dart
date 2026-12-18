import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/app_page_header.dart';
import '../data/api_console_repository.dart';
import '../data/mock_console_data.dart';
import '../domain/subscriber.dart';

/// Guide screen: الباقات — what each plan carries and who is on it.
class ConsolePlansScreen extends StatefulWidget {
  const ConsolePlansScreen({super.key});

  @override
  State<ConsolePlansScreen> createState() => _ConsolePlansScreenState();
}

class _ConsolePlansScreenState extends State<ConsolePlansScreen> {
  /// id, code, name and monthly price as the server holds them.
  List<(String, String, String, int)> _plans = <(String, String, String, int)>[];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    try {
      final List<(String, String, String, int)> rows = await console.plans();
      if (!mounted) return;
      setState(() => _plans = rows);
    } catch (_) {
      // The cards keep the demo copy when the server cannot answer.
    }
  }

  /// Edits one plan's monthly price, the one number the console owns.
  Future<void> _editPrice((String, String, String, int) plan) async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    final Map<String, String>? values = await askForValues(
      context,
      title: 'سعر باقة ${plan.$3}',
      labels: <String>['السعر الشهري بالجنيه'],
      hints: <String>['${plan.$4}'],
    );
    final int? price = int.tryParse((values?['السعر الشهري بالجنيه'] ?? '').trim());
    if (price == null || price < 0) return;
    try {
      await console.updatePlanPrice(plan.$1, price);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتحفظ السعر على السيرفر.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نحفظ السعر دلوقتي.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.consolePlans,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.consoleBarTitle,
            eyebrow: AppStrings.consoleEyebrow,
            headline: AppStrings.consolePlansTitle,
            description: AppStrings.consolePlansBody,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final (String id, String _, String name, int price)
                        in _plans) ...<Widget>[
                      _PlanCard(
                        name: name,
                        price: price,
                        features: _featuresFor(name),
                        onEditPrice: () => _editPrice((id, '', name, price)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    for (final Plan plan in _plans.isEmpty
                        ? MockConsoleData.plans
                        : const <Plan>[]) ...<Widget>[
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    plan.name,
                                    style: AppTypography.cardTitle.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  AppStrings.consolePlanCompanies(
                                    plan.companies,
                                  ),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (final String feature in plan.features)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        feature,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.neutralTint,
                                borderRadius: AppRadius.chipBorder,
                              ),
                              child: Text(
                                AppStrings.consolePlanPrice,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on _ConsolePlansScreenState {
  List<String> _featuresFor(String name) {
    for (final Plan plan in MockConsoleData.plans) {
      if (plan.name == name) return plan.features;
    }
    return const <String>[];
  }
}

/// One plan card: the name, what it carries, and the price the console edits.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.name,
    required this.price,
    required this.features,
    required this.onEditPrice,
  });

  final String name;
  final int price;
  final List<String> features;
  final VoidCallback onEditPrice;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  name,
                  style: AppTypography.cardTitle.copyWith(fontSize: 14),
                ),
              ),
              Text(
                AppStrings.consolePlanCompanies(
                  MockConsoleData.companies,
                ),
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final String feature in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: <Widget>[
                  Icon(Icons.check_rounded, size: 14, color: AppColors.accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onEditPrice,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.neutralTint,
                borderRadius: AppRadius.chipBorder,
              ),
              child: Text(
                'السعر: $price ج.م شهريًا — اضغط للتعديل',
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
