import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../../../core/widgets/app_segmented_tabs.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../today/domain/today_task.dart';
import '../../today/domain/today_work.dart';
import '../../today/presentation/widgets/today_task_card.dart';
import '../domain/agenda_labels.dart';
import '../domain/appointment.dart';
import 'add_appointment_screen.dart';
import 'widgets/agenda_week_strip.dart';
import 'widgets/appointment_tile.dart';

/// Guide screen: الأجندة — the week's viewings, meetings and calls.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  Future<List<Appointment>>? _agenda;
  Future<TodayWork>? _tasks;
  List<Appointment>? _appointments;
  List<TodayTask>? _taskList;
  int _segment = 0;
  String _day = agendaWeekDays[4].label;

  /// Tasks with a save in flight, so a second tap cannot race the first.
  final Set<String> _saving = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _agenda ??= AppScope.of(context).getAgenda();
    _tasks ??= AppScope.of(context).getTodayWork();
  }

  List<Appointment> get _dayAppointments => (_appointments ?? <Appointment>[])
      .where((Appointment item) => item.dayLabel == _day)
      .toList();

  Future<void> _addAppointment() async {
    final DateTime? date = agendaDateForLabel(_day);
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddAppointmentScreen(date: date),
      ),
    );
    if (created ?? false) {
      setState(() => _agenda = AppScope.of(context).getAgenda());
    }
  }

  /// The tick only moves after the server has saved the change. A failure
  /// leaves the task as it was and says so.
  Future<void> _toggleTask(TodayTask task) async {
    if (_saving.contains(task.id)) {
      return;
    }
    setState(() => _saving.add(task.id));
    try {
      final TodayTask saved = await AppScope.of(
        context,
      ).setTaskDone(task, !task.isDone);
      if (!mounted) {
        return;
      }
      setState(() {
        _taskList = (_taskList ?? <TodayTask>[])
            .map((TodayTask item) => item.id == saved.id ? saved : item)
            .toList();
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.todayToggleFailed)),
      );
    } finally {
      if (mounted) {
        setState(() => _saving.remove(task.id));
      }
    }
  }

  Future<void> _openTaskDetails(TodayTask task) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      barrierColor: AppColors.primary.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(task.title, style: AppTypography.cardTitle),
            const SizedBox(height: AppSpacing.xs),
            if (task.time.isNotEmpty)
              _DetailRow(label: AppStrings.appointmentTime, value: task.time),
            if (task.meta.isNotEmpty)
              _DetailRow(label: AppStrings.agendaDetailCustomer, value: task.meta),
          ],
        ),
      ),
    );
  }

  Future<void> _openDetails(Appointment appointment) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      barrierColor: AppColors.primary.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      builder: (BuildContext sheetContext) => _AppointmentDetailsSheet(
        appointment: appointment,
        onRecordResult: () async {
          Navigator.of(sheetContext).pop();
          await _recordResult(appointment);
        },
      ),
    );
  }

  Future<void> _recordResult(Appointment appointment) async {
    final String? outcome = await showAppOptionSheet(
      context,
      title: AppStrings.agendaResultTitle,
      options: const <AppOption>[
        AppOption(value: 'attended', label: AppStrings.agendaOutcomeAttended),
        AppOption(value: 'noShow', label: AppStrings.agendaOutcomeNoShow),
        AppOption(value: 'postponed', label: AppStrings.agendaOutcomePostponed),
      ],
    );
    if (outcome == null || !mounted) {
      return;
    }

    CustomerInterest? interest;
    if (outcome == 'attended') {
      final String? answer = await showAppOptionSheet(
        context,
        title: AppStrings.agendaInterestTitle,
        options: const <AppOption>[
          AppOption(value: 'yes', label: AppStrings.agendaInterestYes),
          AppOption(value: 'no', label: AppStrings.agendaInterestNo),
        ],
      );
      if (answer == null || !mounted) {
        return;
      }
      interest = answer == 'yes'
          ? CustomerInterest.interested
          : CustomerInterest.notInterested;
    }

    setState(() {
      _appointments = (_appointments ?? <Appointment>[])
          .map(
            (Appointment item) => item.id == appointment.id
                ? item.copyWith(
                    outcome: switch (outcome) {
                      'attended' => AppointmentOutcome.attended,
                      'noShow' => AppointmentOutcome.noShow,
                      _ => AppointmentOutcome.postponed,
                    },
                    interest: interest,
                  )
                : item,
          )
          .toList();
    });

    await AppScope.of(context).recordAppointmentResult(
      appointment.id,
      outcome: switch (outcome) {
        'attended' => AppointmentOutcome.attended,
        'noShow' => AppointmentOutcome.noShow,
        _ => AppointmentOutcome.postponed,
      },
      interest: interest,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppStrings.agendaResultSaved)));
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.agenda,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
            onSelect: (AppNavTab tab) => openNavTab(context, tab),
          active: AppNavTab.agenda,
          tabs: navTabsFor(AppScope.sessionOf(context).session),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppPageHero(
                eyebrow: AppStrings.agendaEyebrow,
                title: AppStrings.agendaHeroTitle,
                subtitle: AppStrings.agendaSubtitle,
                actions: <Widget>[
                  AppRoundIconButton(
                    icon: Icons.chevron_left_rounded,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppSegmentedTabs(
                      labels: const <String>[
                        AppStrings.agendaTabAgenda,
                        AppStrings.agendaTabTasks,
                      ],
                      index: _segment,
                      onChanged: (int index) =>
                          setState(() => _segment = index),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_segment == 0) ...<Widget>[
                      AgendaWeekStrip(
                        selected: _day,
                        onSelect: (String day) => setState(() => _day = day),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FutureBuilder<List<Appointment>>(
                        future: _agenda,
                        builder:
                            (
                              BuildContext context,
                              AsyncSnapshot<List<Appointment>> snap,
                            ) {
                              final List<Appointment>? loaded = snap.data;
                              if (snap.hasError) {
                                return _LoadFailed(
                                  onRetry: () => setState(() => _agenda = AppScope.of(context).getAgenda()),
                                );
                              }
                              if (loaded == null) {
                                return Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xxl),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                );
                              }
                              _appointments ??= loaded;
                              final List<Appointment> day = _dayAppointments;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _DayHeader(day: _day, count: day.length),
                                  const SizedBox(height: AppSpacing.xs),
                                  if (day.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.lg,
                                      ),
                                      child: Text(
                                        AppStrings.appointmentCount(0),
                                        textAlign: TextAlign.center,
                                        style: AppTypography.caption,
                                      ),
                                    )
                                  else
                                    for (final Appointment item in day)
                                      AppointmentTile(
                                        appointment: item,
                                        onTap: () => _openDetails(item),
                                      ),
                                  const SizedBox(height: AppSpacing.xs),
                                  AppPrimaryButton(
                                    label: AppStrings.agendaAddAppointment,
                                    icon: Icons.add_rounded,
                                    onPressed: _addAppointment,
                                  ),
                                ],
                              );
                            },
                      ),
                    ] else
                      FutureBuilder<TodayWork>(
                        future: _tasks,
                        builder:
                            (
                              BuildContext context,
                              AsyncSnapshot<TodayWork> snap,
                            ) {
                              final TodayWork? work = snap.data;
                              if (snap.hasError) {
                                return _LoadFailed(
                                  onRetry: () => setState(
                                    () => _tasks = AppScope.of(
                                      context,
                                    ).getTodayWork(),
                                  ),
                                );
                              }
                              if (work == null) {
                                return Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xxl),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                );
                              }
                              final List<TodayTask> tasks =
                                  _taskList ??= work.tasks;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _DayHeader(day: _day, count: tasks.length),
                                  const SizedBox(height: AppSpacing.xs),
                                  if (tasks.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.lg,
                                      ),
                                      child: Text(
                                        AppStrings.todayEmpty,
                                        textAlign: TextAlign.center,
                                        style: AppTypography.caption,
                                      ),
                                    )
                                  else
                                    for (final TodayTask task in tasks)
                                      TodayTaskCard(
                                        task: task,
                                        onToggle: () => _toggleTask(task),
                                        onOpen: () => _openTaskDetails(task),
                                      ),
                                ],
                              );
                            },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.count});

  final String day;
  final int count;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = day.split(' ');
    final String title = parts.length == 2
        ? '${parts[0]}، ${parts[1]} ديسمبر'
        : day;

    return Row(
      children: <Widget>[
        Text(title, style: AppTypography.sectionTitle),
        const Spacer(),
        Text(
          AppStrings.appointmentCount(count),
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Details the guide asks for: time, duration, employee, place, confirmation.
class _AppointmentDetailsSheet extends StatelessWidget {
  const _AppointmentDetailsSheet({
    required this.appointment,
    required this.onRecordResult,
  });

  final Appointment appointment;
  final VoidCallback onRecordResult;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              AppStrings.agendaDetailsTitle,
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(appointment.title, style: AppTypography.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    '${appointment.leadName} · '
                    '${appointmentTypeLabel(appointment.type)}',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _DetailRow(
                    label: AppStrings.appointmentTime,
                    value: '${appointment.dayLabel} · ${appointment.timeLabel}',
                  ),
                  _DetailRow(
                    label: AppStrings.appointmentDuration,
                    value: AppStrings.duration(appointment.durationMinutes),
                  ),
                  _DetailRow(
                    label: AppStrings.appointmentEmployee,
                    value: appointment.ownerName,
                  ),
                  _DetailRow(
                    label: AppStrings.appointmentPlace,
                    value: appointment.place,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppStatusChip(
                      label: appointment.confirmationSent
                          ? AppStrings.agendaConfirmationSent
                          : AppStrings.agendaConfirmationPending,
                      background: appointment.confirmationSent
                          ? AppColors.mintChip
                          : AppColors.sandChip,
                      foreground: appointment.confirmationSent
                          ? AppColors.accent
                          : AppColors.sandText,
                    ),
                  ),
                ],
              ),
            ),
            if (appointment.needsResult) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: AppStrings.agendaRecordResult,
                onPressed: onRecordResult,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown instead of a spinner that never ends: a screen that failed says so and
/// offers the retry, so the person is never stuck on a loading dot.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: <Widget>[
          Text(
            'مقدرناش نحمّل الأجندة دلوقتي.',
            style: AppTypography.bodyStrong.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 6),
          TextButton(onPressed: onRetry, child: const Text('جرّب تاني')),
        ],
      ),
    );
  }
}
