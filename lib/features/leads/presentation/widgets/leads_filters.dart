import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_filter_chip.dart';

/// Stage / owner / source filters above the leads list.
class LeadsFilters extends StatelessWidget {
  const LeadsFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        Expanded(child: AppFilterChip(label: AppStrings.filterStage)),
        SizedBox(width: AppSpacing.xs),
        Expanded(child: AppFilterChip(label: AppStrings.filterOwner)),
        SizedBox(width: AppSpacing.xs),
        Expanded(child: AppFilterChip(label: AppStrings.filterSource)),
      ],
    );
  }
}
