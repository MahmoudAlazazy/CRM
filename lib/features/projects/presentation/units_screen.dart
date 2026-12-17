import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_page_header.dart';
import '../domain/project.dart';

/// Guide screen: الوحدات — the unit table of one project.
class UnitsScreen extends StatefulWidget {
  const UnitsScreen({required this.project, super.key});

  final Project project;

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  Future<List<Unit>>? _units;
  UnitStatus? _filter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _units ??= AppScope.of(context).getUnits(widget.project.id);
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.units,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.projectsBarTitle,
              eyebrow: AppStrings.projectsEyebrow,
              headline: '${AppStrings.unitsTitle} · ${widget.project.name}',
              leadingIcon: Icons.chevron_left_rounded,
              onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: FutureBuilder<List<Unit>>(
                future: _units,
                builder:
                    (BuildContext context, AsyncSnapshot<List<Unit>> snap) {
                      final List<Unit>? units = snap.data;
                      if (units == null) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        );
                      }

                      final List<Unit> shown = _filter == null
                          ? units
                          : units
                                .where((Unit unit) => unit.status == _filter)
                                .toList();

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.sm,
                          AppSpacing.page,
                          AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _Filters(
                              selected: _filter,
                              onSelect: (UnitStatus? status) =>
                                  setState(() => _filter = status),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            if (shown.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.xl,
                                ),
                                child: Text(
                                  AppStrings.unitsEmpty,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption,
                                ),
                              )
                            else
                              for (final Unit unit in shown)
                                _UnitCard(unit: unit),
                          ],
                        ),
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.selected, required this.onSelect});

  final UnitStatus? selected;
  final ValueChanged<UnitStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    final List<(String, UnitStatus?)> options = <(String, UnitStatus?)>[
      (AppStrings.unitsFilterAll, null),
      (AppStrings.unitsFilterAvailable, UnitStatus.available),
      (AppStrings.unitsFilterReserved, UnitStatus.reserved),
      (AppStrings.unitsFilterSold, UnitStatus.sold),
    ];

    return Row(
      children: <Widget>[
        for (final (String label, UnitStatus? status) in options)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Material(
                color: selected == status
                    ? AppColors.navPill
                    : AppColors.surface,
                borderRadius: AppRadius.chipBorder,
                child: InkWell(
                  onTap: () => onSelect(status),
                  borderRadius: AppRadius.chipBorder,
                  child: Container(
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.chipBorder,
                      border: Border.all(
                        color: selected == status
                            ? AppColors.navPill
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.captionStrong.copyWith(
                        fontSize: 11.5,
                        color: selected == status
                            ? AppColors.accent
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final (
      String label,
      Color background,
      Color foreground,
    ) = switch (unit.status) {
      UnitStatus.available => (
        AppStrings.unitsFilterAvailable,
        AppColors.mintChip,
        AppColors.accent,
      ),
      UnitStatus.reserved => (
        AppStrings.unitsFilterReserved,
        AppColors.sandChip,
        AppColors.sandText,
      ),
      UnitStatus.sold => (
        AppStrings.unitsFilterSold,
        AppColors.neutralTint,
        AppColors.textSecondary,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(unit.code, style: AppTypography.cardTitle),
                const SizedBox(width: 6),
                Text(
                  '${unit.type} · ${unit.area} ${AppStrings.unitMeter}',
                  style: AppTypography.caption.copyWith(fontSize: 10.5),
                ),
                const Spacer(),
                AppStatusChip(
                  label: label,
                  background: background,
                  foreground: foreground,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                _Field(label: AppStrings.unitFloor, value: '${unit.floor}'),
                _Field(
                  label: AppStrings.unitPrice,
                  value: AppStrings.money(unit.price),
                ),
                _Field(
                  label: AppStrings.unitDownPayment,
                  value: AppStrings.money(unit.downPayment),
                ),
                _Field(
                  label: AppStrings.unitInstallment,
                  value: '${unit.installmentYears} ${AppStrings.unitYear}',
                ),
              ],
            ),
            if (unit.customerName != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                unit.status == UnitStatus.sold
                    ? AppStrings.unitSoldTo(unit.customerName!)
                    : AppStrings.unitReservedFor(unit.customerName!),
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 9.5,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: AppTypography.captionStrong.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
