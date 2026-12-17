import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Guide screen: الإشعارات — what reaches each employee, and where.
class SettingsNotificationsScreen extends StatefulWidget {
  const SettingsNotificationsScreen({super.key});

  @override
  State<SettingsNotificationsScreen> createState() =>
      _SettingsNotificationsScreenState();
}

class _SettingsNotificationsScreenState
    extends State<SettingsNotificationsScreen> {
  static const List<String> _types = <String>[
    'رسالة جديدة',
    'ليد جديد اتوزّع عليك',
    'ميعاد معاينة قرب',
    'ليد مستني رد',
    'تقرير الأسبوع',
  ];

  late final List<List<bool>> _channels = <List<bool>>[
    <bool>[true, true, false],
    <bool>[true, true, true],
    <bool>[true, true, false],
    <bool>[true, false, false],
    <bool>[true, false, true],
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsNotifications,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.settingsNotifications,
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
                      AppStrings.settingsNotificationsBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Spacer(),
                              for (final String channel
                                  in AppStrings.settingsNotificationChannels)
                                SizedBox(
                                  width: 62,
                                  child: Text(
                                    channel,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (int i = 0; i < _types.length; i++) ...<Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _types[i],
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                for (int j = 0; j < 3; j++)
                                  SizedBox(
                                    width: 62,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () =>
                                            _channels[i][j] = !_channels[i][j],
                                      ),
                                      child: Icon(
                                        _channels[i][j]
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                  .radio_button_unchecked_rounded,
                                        size: 17,
                                        color: _channels[i][j]
                                            ? AppColors.accent
                                            : AppColors.progressTrack,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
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
