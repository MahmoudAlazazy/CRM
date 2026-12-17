import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/lead_profile.dart';

/// "سجل التواصل" timeline.
class ContactLogCard extends StatelessWidget {
  const ContactLogCard({required this.entries, super.key});

  final List<ContactLogEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            AppStrings.contactLogTitle,
            textAlign: TextAlign.start,
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 4),
          for (int index = 0; index < entries.length; index++)
            _ContactLogRow(
              entry: entries[index],
              showConnector: index != entries.length - 1,
            ),
        ],
      ),
    );
  }
}

class _ContactLogRow extends StatelessWidget {
  const _ContactLogRow({required this.entry, required this.showConnector});

  final ContactLogEntry entry;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            Container(
              margin: const EdgeInsets.only(top: 5),
              height: 8,
              width: 8,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
            ),
            if (showConnector)
              Container(width: 1, height: 6, color: AppColors.border),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.title,
                  style: AppTypography.bodyStrong.copyWith(height: 1.2),
                ),
                const SizedBox(height: 1),
                Text(
                  entry.meta,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
