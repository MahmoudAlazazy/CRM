import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_picker_field.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_top_bar.dart';

/// One row of the column mapping: what the file has and where it goes.
class _ColumnMap {
  const _ColumnMap({required this.fileColumn, required this.systemField});

  final String fileColumn;
  final String systemField;
}

/// Guide screen: استيراد عملاء من Excel.
class ExcelImportScreen extends StatefulWidget {
  const ExcelImportScreen({super.key});

  @override
  State<ExcelImportScreen> createState() => _ExcelImportScreenState();
}

class _ExcelImportScreenState extends State<ExcelImportScreen> {
  bool _fileChosen = false;
  String _distribution = '';

  static const List<_ColumnMap> _maps = <_ColumnMap>[
    _ColumnMap(fileColumn: 'الاسم', systemField: 'اسم العميل'),
    _ColumnMap(fileColumn: 'الموبايل', systemField: 'رقم الموبايل'),
    _ColumnMap(fileColumn: 'المنطقة', systemField: 'المنطقة'),
    _ColumnMap(fileColumn: 'الميزانية', systemField: 'الميزانية'),
    _ColumnMap(fileColumn: 'المصدر', systemField: 'مصدر الليد'),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.excelImport,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.excelTitle,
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
                      AppStrings.excelBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (!_fileChosen)
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.upload_file_outlined,
                                  size: 22,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    AppStrings.excelPickFile,
                                    style: AppTypography.cardTitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppStrings.excelPickFileBody,
                              style: AppTypography.caption.copyWith(
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppPrimaryButton(
                              label: AppStrings.excelChooseFile,
                              icon: Icons.folder_open_rounded,
                              onPressed: () =>
                                  setState(() => _fileChosen = true),
                            ),
                          ],
                        ),
                      )
                    else ...<Widget>[
                      AppCard(
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.description_outlined,
                              size: 22,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    AppStrings.excelFileName,
                                    style: AppTypography.cardTitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    AppStrings.excelFileRows,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppStatusChip(
                              label: AppStrings.excelReady,
                              background: AppColors.mintChip,
                              foreground: AppColors.accent,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.excelMappingTitle,
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        child: Column(
                          children: <Widget>[
                            for (final _ColumnMap map in _maps)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        map.fileColumn,
                                        style: AppTypography.captionStrong
                                            .copyWith(fontSize: 11.5),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 15,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        map.systemField,
                                        textAlign: TextAlign.end,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: AppColors.blueText,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              AppStrings.excelDuplicatesNote,
                              style: AppTypography.caption.copyWith(
                                fontSize: 10.5,
                                color: AppColors.blueText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppPickerField(
                        label: AppStrings.excelDistribution,
                        value: _distribution,
                        hint: AppStrings.excelDistributionHint,
                        onTap: () async {
                          final String? value = await showAppOptionSheet(
                            context,
                            title: AppStrings.excelDistribution,
                            options: const <AppOption>[
                              AppOption(
                                value: 'none',
                                label: AppStrings.excelDistributionNone,
                              ),
                              AppOption(
                                value: 'auto',
                                label: AppStrings.excelDistributionAuto,
                              ),
                            ],
                          );
                          if (value != null) {
                            setState(
                              () => _distribution = value == 'auto'
                                  ? AppStrings.excelDistributionAuto
                                  : AppStrings.excelDistributionNone,
                            );
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppPrimaryButton(
                        label: AppStrings.excelStart,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(AppStrings.excelStarted),
                            ),
                          );
                          Navigator.of(context).pop();
                        },
                      ),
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
