import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_top_bar.dart';
import 'building_pattern.dart';
import 'trial_banner.dart';

/// The full page header: the bar plus the green hero block under it.
///
/// Same build as the leads header, so every screen opens with the large
/// header the design uses instead of a bar on its own.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    required this.eyebrow,
    required this.headline,
    this.description,
    this.leadingIcon,
    this.onLeading,
    this.trailingIcon,
    this.onTrailing,
    this.barTitle = '',
    super.key,
  });

  /// Small line above the headline.
  final String eyebrow;

  /// The large screen title.
  final String headline;

  /// The line under the headline.
  final String? description;

  final IconData? leadingIcon;
  final VoidCallback? onLeading;
  final IconData? trailingIcon;
  final VoidCallback? onTrailing;

  /// Title shown inside the bar itself, when the screen wants one.
  final String barTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTopBar(
          title: barTitle,
          leadingIcon: leadingIcon,
          onLeading: onLeading,
          trailingIcon: trailingIcon,
          onTrailing: onTrailing,
          roundedBottom: false,
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: AppRadius.headerBottom,
          ),
          child: Stack(
            children: <Widget>[
              const Positioned(
                left: 0,
                bottom: 0,
                child: BuildingPattern(size: Size(186, 104)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  34,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      eyebrow,
                      textAlign: TextAlign.start,
                      style: AppTypography.eyebrow.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      headline,
                      textAlign: TextAlign.start,
                      style: AppTypography.heroTitle.copyWith(height: 1.32),
                    ),
                    if (description != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        description!,
                        textAlign: TextAlign.start,
                        style: AppTypography.bodyOnPrimary,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        // The trial banner sits under the hero on every screen that uses this
        // header, so an ended trial is visible everywhere.
        const TrialBanner(),
      ],
    );
  }
}
