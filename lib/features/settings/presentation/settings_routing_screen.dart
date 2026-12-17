import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_switch_row.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Guide screen: قواعد التوزيع — how each source's leads are handed out.
class SettingsRoutingScreen extends StatefulWidget {
  const SettingsRoutingScreen({super.key});

  @override
  State<SettingsRoutingScreen> createState() => _SettingsRoutingScreenState();
}

class _SettingsRoutingScreenState extends State<SettingsRoutingScreen> {
  static const List<(String, String, String, String, String)> _sources =
      <(String, String, String, String, String)>[
        ('واتساب', 'بالتناوب', 'فريق أ', 'بعد ساعة', 'مدير الفريق'),
        ('فورم الموقع', 'بالأوزان', 'فريق ب', 'بعد 30 دقيقة', 'مدير الفريق'),
        (
          'ليد جديد من الإعلانات',
          'بالتناوب',
          'كل الفرق',
          'بعد ساعتين',
          'المدير',
        ),
      ];

  final List<bool> _extra = <bool>[true, true, false, true, false];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsRouting,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.settingsRouting,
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
                      AppStrings.settingsRoutingBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final (String, String, String, String, String) source
                        in _sources)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                source.$1,
                                style: AppTypography.cardTitle.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _Row(
                                label: AppStrings.settingsRoutingHow,
                                value: source.$2,
                              ),
                              const SizedBox(height: 6),
                              _Row(
                                label: AppStrings.settingsRoutingTo,
                                value: source.$3,
                              ),
                              const SizedBox(height: 6),
                              _Row(
                                label: AppStrings.settingsRoutingPull,
                                value: source.$4,
                              ),
                              const SizedBox(height: 6),
                              _Row(
                                label: AppStrings.settingsRoutingThen,
                                value: source.$5,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.settingsRoutingExtra,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _extra.length; i++) ...<Widget>[
                            AppSwitchRow(
                              label: _extraLabels[i].$1,
                              subtitle: _extraLabels[i].$2,
                              value: _extra[i],
                              onChanged: (bool value) =>
                                  setState(() => _extra[i] = value),
                            ),
                            if (i != _extra.length - 1)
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

  static const List<(String, String)> _extraLabels = <(String, String)>[
    ('العميل القديم لنفس السيلز', 'لو رجع تاني يروح لنفس اللي كان بيتابعه.'),
    (
      'السحب لو المرحلة ما اتحدثتش',
      'لو العميل مفيش عليه حركة، بيتسحب ويترجع للتوزيع.',
    ),
    (
      'أقصى عدد محادثات للسيلز',
      'مش بياخد محادثة جديدة قبل ما يخلّص اللي عنده.',
    ),
    ('تنبيه المدير لو ليد استنى كتير', 'المدير بياخد تنبيه لو ليد مستني رد.'),
    ('التوزيع بالأوزان', 'كل سيلز بياخد نسبة من الليدز حسب وزنه.'),
  ];
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 10.5,
            color: AppColors.textMuted,
          ),
        ),
        const Spacer(),
        Text(value, style: AppTypography.captionStrong.copyWith(fontSize: 11)),
      ],
    );
  }
}
