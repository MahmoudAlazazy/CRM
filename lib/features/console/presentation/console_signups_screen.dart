import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Guide screen: التسجيلات — where new companies stop on the way to paying.
class ConsoleSignupsScreen extends StatelessWidget {
  const ConsoleSignupsScreen({super.key});

  static const List<(String, int, String)> _steps = <(String, int, String)>[
    ('زار صفحة التسجيل', 240, ''),
    ('عمل حساب', 168, '30%'),
    ('ربط واتساب', 92, '45%'),
    ('دعى الفريق', 61, '34%'),
    ('دفع', 38, '38%'),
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
            AppTopBar(
              title: AppStrings.consoleSignupsTitle,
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
                    Text(
                      AppStrings.consoleSignupsBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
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
                                value: _steps[i].$2 / _steps[0].$2,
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
                                    _steps[i + 1].$3.isEmpty
                                        ? ''
                                        : AppStrings.consoleDropOff(
                                            _steps[i + 1].$3,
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
