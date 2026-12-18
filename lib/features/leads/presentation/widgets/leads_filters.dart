import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_filter_chip.dart';

/// Stage / owner / source filters above the leads list.
///
/// Each chip shows the choice it is holding, and the screen turns all three into
/// query parameters, so the server does the filtering and the count that comes
/// back always matches what is on screen.
class LeadsFilters extends StatelessWidget {
  const LeadsFilters({
    required this.stageLabel,
    required this.ownerLabel,
    required this.sourceLabel,
    required this.onStage,
    required this.onOwner,
    required this.onSource,
    this.onClear,
    super.key,
  });

  final String stageLabel;
  final String ownerLabel;
  final String sourceLabel;
  final VoidCallback onStage;
  final VoidCallback onOwner;
  final VoidCallback onSource;

  /// Shown only when at least one filter is set.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: AppFilterChip(label: stageLabel, onTap: onStage)),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: AppFilterChip(label: ownerLabel, onTap: onOwner)),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: AppFilterChip(label: sourceLabel, onTap: onSource)),
          ],
        ),
        if (onClear != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: onClear,
              child: const Text(AppStrings.clearFilters),
            ),
          ),
      ],
    );
  }
}
