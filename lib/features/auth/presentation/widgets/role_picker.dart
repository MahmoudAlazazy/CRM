import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/app_role.dart';
import '../session_controller.dart';

/// Demo-only bar: pick the role to sign in with until a backend exists.
class RolePicker extends StatelessWidget {
  const RolePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final AppRole role in AppRole.values)
                _RoleChip(
                  label: role.label,
                  isActive: role == session.role,
                  onTap: () => session.switchRole(role),
                ),
            ],
          ),
        ],
      );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.navPill : AppColors.surface,
      borderRadius: AppRadius.chipBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chipBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: AppRadius.chipBorder,
            border: Border.all(
              color: isActive ? AppColors.secondary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.captionStrong.copyWith(
              fontSize: 11,
              color: isActive ? AppColors.secondary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
