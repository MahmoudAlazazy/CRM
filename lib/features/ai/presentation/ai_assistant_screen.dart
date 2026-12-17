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
import '../data/mock_ai_data.dart';
import '../domain/ai_models.dart';

/// Guide screen: مساعد السيلز — every assist with its own switch.
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  late final List<bool> _values = <bool>[
    for (final AssistantFeature feature in MockAiData.features) feature.enabled,
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.aiAssistant,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.aiAssistantTitle,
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
                      AppStrings.aiAssistantBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (
                      int i = 0;
                      i < MockAiData.features.length;
                      i++
                    ) ...<Widget>[
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: AppSwitchRow(
                          label: MockAiData.features[i].title,
                          subtitle: MockAiData.features[i].body,
                          value: _values[i],
                          onChanged: (bool value) =>
                              setState(() => _values[i] = value),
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
