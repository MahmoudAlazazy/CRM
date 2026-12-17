import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_typography.dart';

/// "نتائج ٤" + "كل العملاء" header above the list.
class LeadsResults extends StatelessWidget {
  const LeadsResults({required this.resultsLabel, super.key});

  final String resultsLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          resultsLabel,
          textAlign: TextAlign.start,
          style: AppTypography.caption.copyWith(fontSize: 11),
        ),
        const Text(
          AppStrings.allLeads,
          textAlign: TextAlign.start,
          style: AppTypography.sectionTitle,
        ),
      ],
    );
  }
}
