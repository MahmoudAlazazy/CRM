import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'app_text_field.dart';

/// A small sheet that asks for one or two values and returns them.
///
/// Used by the buttons that add something (a role, an invitation) so the action
/// asks for what the server needs instead of doing nothing.
Future<Map<String, String>?> askForValues(
  BuildContext context, {
  required String title,
  required List<String> labels,
  required List<String> hints,
  String confirmLabel = 'حفظ',
  List<String>? initial,
}) {
  final List<TextEditingController> controllers = <TextEditingController>[
    for (int i = 0; i < labels.length; i++)
      TextEditingController(
        text: initial != null && i < initial.length ? initial[i] : '',
      ),
  ];
  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            for (int i = 0; i < labels.length; i++) ...<Widget>[
              AppTextField(
                label: labels[i],
                hint: hints[i],
                controller: controllers[i],
                height: 44,
                labelGap: 8,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.xs),
            AppPrimaryButton(
              label: confirmLabel,
              onPressed: () {
                Navigator.of(sheetContext).pop(<String, String>{
                  for (int i = 0; i < labels.length; i++)
                    labels[i]: controllers[i].text.trim(),
                });
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            AppOutlinedButton(
              label: AppStrings.cancelAction,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      );
    },
  );
}
