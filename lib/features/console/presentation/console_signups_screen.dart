import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../data/api_console_repository.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/safe_ratio.dart';

/// Guide screen: التسجيلات — where new companies stop on the way to paying.
class ConsoleSignupsScreen extends StatefulWidget {
  const ConsoleSignupsScreen({super.key});

  @override
  State<ConsoleSignupsScreen> createState() => _ConsoleSignupsScreenState();
}

class _ConsoleSignupsScreenState extends State<ConsoleSignupsScreen> {
  List<(String, String, String, int)> _requests =
      <(String, String, String, int)>[];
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
      final List<(String, String, String, int)> rows = await console.requests();
      if (!mounted) return;
      setState(() => _requests = rows);
    } catch (_) {
      // Nothing to decide when the server cannot answer.
    }
  }

  Future<void> _decide((String, String, String, int) request, bool approve) async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    try {
      await console.decideRequest(request.$1, approve);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(approve ? 'اتقبل الطلب.' : 'اترفض الطلب.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نسجل القرار دلوقتي.')),
      );
    }
  }

  static const List<(String, int, String)> _steps = <(String, int, String)>[
    ('زار صفحة التسجيل', 240, '70%'),
    ('عمل حساب', 168, '55%'),
    ('دعى الفريق', 61, '62%'),
    ('دفع', 38, ''),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.consoleSignups,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.consoleBarTitle,
              eyebrow: AppStrings.consoleEyebrow,
              headline: AppStrings.consoleSignupsTitle,
              description: AppStrings.consoleSignupsBody,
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
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _steps.length; i++) ...<Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _steps[i].$1,
                                    style: AppTypography.captionStrong.copyWith(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${_steps[i].$2}',
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: safeRatio(_steps[i].$2, _steps[0].$2),
                                minHeight: 8,
                                backgroundColor: AppColors.progressTrack,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  i == 2
                                      ? AppColors.sandText
                                      : AppColors.accent,
                                ),
                              ),
                            ),
                            if (i != _steps.length - 1) ...<Widget>[
                              const SizedBox(height: 4),
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.south_rounded,
                                    size: 12,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _steps[i].$3.isEmpty
                                        ? ''
                                        : AppStrings.consoleDropOff(
                                            _steps[i].$3,
                                          ),
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ],
                      ),
                    ),
                    if (_requests.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'طلبات الاشتراك المفتوحة',
                        style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      for (final (String id, String company, String plan, int price)
                          in _requests) ...<Widget>[
                        AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                company,
                                style: AppTypography.cardTitle.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$plan — $price ج.م شهريًا',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: AppPrimaryButton(
                                      label: 'موافقة',
                                      icon: Icons.check_rounded,
                                      onPressed: () => _decide(
                                        (id, company, plan, price),
                                        true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: AppOutlinedButton(
                                      label: 'رفض',
                                      icon: Icons.close_rounded,
                                      onPressed: () => _decide(
                                        (id, company, plan, price),
                                        false,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                      ],
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    const AppInfoPanel(
                      icon: Icons.lightbulb_outline_rounded,
                      title: AppStrings.consoleSignupsHint,
                    ),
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
