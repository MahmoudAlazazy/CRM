import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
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
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_page_header.dart';
import '../domain/appointment.dart';
import 'widgets/appointment_tile.dart';

/// Guide screen: إضافة ميعاد جديد — the form behind "إضافة موعد".
class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({this.date, super.key});

  /// The day the agenda had selected when the form opened.
  final DateTime? date;

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _placeController = TextEditingController();

  String _customer = '';
  String _time = '';
  int _duration = 30;
  AppointmentType? _type;
  String _place = '';
  String _employee = '';
  bool _saving = false;

  /// Demo availability: the two slots the guide's example marks as taken.
  static const Map<String, List<String>> _busy = <String, List<String>>{
    'عمر حسن': <String>['12:30 م'],
    'سلمى ناصر': <String>['3:00 م'],
  };

  bool get _employeeBusy =>
      _employee.isNotEmpty && (_busy[_employee] ?? <String>[]).contains(_time);

  bool get _canSave =>
      _customer.isNotEmpty &&
      _title.text.trim().isNotEmpty &&
      _time.isNotEmpty &&
      _type != null &&
      _place.trim().isNotEmpty &&
      _employee.isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    _placeController.dispose();
    super.dispose();
  }

  Future<String?> _pick({
    required String title,
    required List<AppOption> options,
  }) async {
    final String? value = await showAppOptionSheet(
      context,
      title: title,
      options: options,
    );
    if (value == null || !mounted) {
      return null;
    }
    return value;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await AppScope.of(context).createAppointment(
      AppointmentDraft(
        title: _title.text.trim(),
        leadName: _customer,
        ownerName: _employee,
        type: _type!,
        timeLabel: _time,
        durationMinutes: _duration,
        place: _place.trim(),
        sendConfirmation: true,
        remindCustomer: true,
        remindEmployee: true,
        date: widget.date,
      ),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppStrings.appointmentSaved)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.addAppointment,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.agendaBarTitle,
            eyebrow: AppStrings.agendaEyebrow,
            headline: AppStrings.appointmentNew,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppPickerField(
                      label: AppStrings.appointmentCustomer,
                      value: _customer,
                      hint: AppStrings.appointmentHintCustomer,
                      onTap: () async {
                        final String? value = await _pick(
                          title: AppStrings.appointmentCustomer,
                          options: const <AppOption>[
                            AppOption(value: 'مريم عادل', label: 'مريم عادل'),
                            AppOption(value: 'أحمد سامي', label: 'أحمد سامي'),
                            AppOption(value: 'ندي محمود', label: 'ندي محمود'),
                          ],
                        );
                        if (value != null) {
                          setState(() => _customer = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: AppStrings.appointmentTitle,
                      controller: _title,
                      hint: AppStrings.typeViewingAgenda,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPickerField(
                      label: AppStrings.appointmentTime,
                      value: _time,
                      hint: AppStrings.appointmentHintTime,
                      onTap: () async {
                        final String? value = await _pick(
                          title: AppStrings.appointmentTime,
                          options: const <AppOption>[
                            AppOption(value: '10:00 ص', label: '10:00 ص'),
                            AppOption(value: '11:30 ص', label: '11:30 ص'),
                            AppOption(value: '12:30 م', label: '12:30 م'),
                            AppOption(value: '3:00 م', label: '3:00 م'),
                            AppOption(value: '5:00 م', label: '5:00 م'),
                          ],
                        );
                        if (value != null) {
                          setState(() => _time = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPickerField(
                      label: AppStrings.appointmentDuration,
                      value: AppStrings.duration(_duration),
                      hint: AppStrings.appointmentHintDuration,
                      onTap: () async {
                        final String? value = await _pick(
                          title: AppStrings.appointmentDuration,
                          options: const <AppOption>[
                            AppOption(value: '15', label: '15 دقيقة'),
                            AppOption(value: '30', label: '30 دقيقة'),
                            AppOption(value: '45', label: '45 دقيقة'),
                            AppOption(value: '60', label: 'ساعة'),
                          ],
                        );
                        if (value != null) {
                          setState(() => _duration = int.parse(value));
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPickerField(
                      label: AppStrings.appointmentType,
                      value: _type == null ? '' : appointmentTypeLabel(_type!),
                      hint: AppStrings.appointmentHintType,
                      onTap: () async {
                        final String? value = await _pick(
                          title: AppStrings.appointmentType,
                          options: const <AppOption>[
                            AppOption(
                              value: 'viewing',
                              label: AppStrings.typeViewingAgenda,
                              icon: Icons.home_work_outlined,
                            ),
                            AppOption(
                              value: 'onlineMeeting',
                              label: AppStrings.typeOnlineMeeting,
                              icon: Icons.videocam_outlined,
                            ),
                            AppOption(
                              value: 'call',
                              label: AppStrings.typeCallAgenda,
                              icon: Icons.call_outlined,
                            ),
                            AppOption(
                              value: 'office',
                              label: AppStrings.typeOfficeAgenda,
                              icon: Icons.business_outlined,
                            ),
                          ],
                        );
                        if (value != null) {
                          setState(() {
                            _type = AppointmentType.values.firstWhere(
                              (AppointmentType item) => item.name == value,
                            );
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: AppStrings.appointmentPlace,
                      controller: _placeController,
                      hint: AppStrings.appointmentPlace,
                      onChanged: (String value) => _place = value,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPickerField(
                      label: AppStrings.appointmentEmployee,
                      value: _employee,
                      hint: AppStrings.appointmentHintEmployee,
                      onTap: () async {
                        final String? value = await _pick(
                          title: AppStrings.appointmentEmployee,
                          options: const <AppOption>[
                            AppOption(value: 'عمر حسن', label: 'عمر حسن'),
                            AppOption(value: 'سلمى ناصر', label: 'سلمى ناصر'),
                          ],
                        );
                        if (value != null) {
                          setState(() => _employee = value);
                        }
                      },
                    ),
                    if (_employee.isNotEmpty && _time.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        color: _employeeBusy
                            ? AppColors.sandChip
                            : AppColors.mintChip,
                        child: Text(
                          _employeeBusy
                              ? AppStrings.appointmentEmployeeBusy
                              : AppStrings.appointmentEmployeeFree,
                          style: AppTypography.captionStrong.copyWith(
                            fontSize: 11.5,
                            color: _employeeBusy
                                ? AppColors.sandText
                                : AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.appointmentConfirmWhatsapp,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPrimaryButton(
                      label: AppStrings.appointmentSave,
                      onPressed: _canSave ? _save : null,
                      isLoading: _saving,
                    ),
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
