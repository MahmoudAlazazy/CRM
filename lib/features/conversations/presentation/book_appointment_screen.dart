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
import '../../../core/widgets/app_page_header.dart';
import '../../agenda/domain/appointment.dart';
import '../../agenda/presentation/widgets/appointment_tile.dart';

/// Guide screen: حجز معاينة من المحادثة — booking without leaving the chat.
class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({required this.customerName, super.key});

  final String customerName;

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  AppointmentType? _type;
  String _time = '';
  int _duration = 30;
  String _place = '';
  String _attendees = '';
  bool _sendConfirmation = true;
  bool _remindDayBefore = true;
  bool _remindEmployee = true;
  bool _saving = false;

  bool get _canSave =>
      _type != null && _time.isNotEmpty && _place.trim().isNotEmpty;

  Future<String?> _pick(String title, List<AppOption> options) =>
      showAppOptionSheet(context, title: title, options: options);

  Future<void> _save() async {
    setState(() => _saving = true);
    await AppScope.of(context).createAppointment(
      AppointmentDraft(
        title: appointmentTypeLabel(_type!),
        leadName: widget.customerName,
        ownerName: 'عمر حسن',
        type: _type!,
        timeLabel: _time,
        durationMinutes: _duration,
        place: _place.trim(),
        sendConfirmation: _sendConfirmation,
        remindCustomer: _remindDayBefore,
        remindEmployee: _remindEmployee,
      ),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.bookingSaved)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.bookAppointment,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.conversationsBarTitle,
            eyebrow: AppStrings.conversationsEyebrow,
            headline: '${AppStrings.bookingTitle} · ${widget.customerName}',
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
                    AppPickerField(
                      label: AppStrings.appointmentType,
                      value: _type == null ? '' : appointmentTypeLabel(_type!),
                      hint: AppStrings.appointmentHintType,
                      onTap: () async {
                        final String? value = await _pick(
                          AppStrings.appointmentType,
                          const <AppOption>[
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
                    AppPickerField(
                      label: AppStrings.appointmentTime,
                      value: _time,
                      hint: AppStrings.appointmentHintTime,
                      onTap: () async {
                        final String? value = await _pick(
                          AppStrings.appointmentTime,
                          const <AppOption>[
                            AppOption(value: '10:00 ص', label: '10:00 ص'),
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
                          AppStrings.appointmentDuration,
                          const <AppOption>[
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
                      label: AppStrings.appointmentPlace,
                      value: _place,
                      hint: AppStrings.appointmentPlace,
                      onTap: () async {
                        final String? value = await _pick(
                          AppStrings.appointmentPlace,
                          const <AppOption>[
                            AppOption(
                              value: 'التجمع الخامس · مشروع سكنا 1',
                              label: 'التجمع الخامس · مشروع سكنا 1',
                            ),
                            AppOption(value: 'مكتب سكنا', label: 'مكتب سكنا'),
                            AppOption(value: 'أونلاين', label: 'أونلاين'),
                          ],
                        );
                        if (value != null) {
                          setState(() => _place = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPickerField(
                      label: AppStrings.bookingAttendees,
                      value: _attendees,
                      hint: AppStrings.bookingAttendeesHint,
                      onTap: () async {
                        final String? value = await _pick(
                          AppStrings.bookingAttendees,
                          const <AppOption>[
                            AppOption(
                              value: 'العميل والموظف',
                              label: 'العميل والموظف',
                            ),
                            AppOption(
                              value: 'العميل والموظف والمدير',
                              label: 'العميل والموظف والمدير',
                            ),
                          ],
                        );
                        if (value != null) {
                          setState(() => _attendees = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        children: <Widget>[
                          _ToggleRow(
                            label: AppStrings.bookingSendConfirmation,
                            value: _sendConfirmation,
                            onChanged: (bool value) =>
                                setState(() => _sendConfirmation = value),
                          ),
                          const SizedBox(height: 12),
                          _ToggleRow(
                            label: AppStrings.bookingRemindDay,
                            value: _remindDayBefore,
                            onChanged: (bool value) =>
                                setState(() => _remindDayBefore = value),
                          ),
                          const SizedBox(height: 12),
                          _ToggleRow(
                            label: AppStrings.bookingRemindEmployee,
                            value: _remindEmployee,
                            onChanged: (bool value) =>
                                setState(() => _remindEmployee = value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppPrimaryButton(
                      label: AppStrings.bookingSave,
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

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 11.5),
          ),
        ),
        GestureDetector(
          onTap: () => onChanged(!value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 24,
            width: 42,
            padding: const EdgeInsets.all(2),
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: value ? AppColors.secondary : AppColors.progressTrack,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              height: 20,
              width: 20,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
