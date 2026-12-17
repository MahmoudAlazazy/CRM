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
import '../../../core/widgets/app_segmented_tabs.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_page_header.dart';

/// Guide screens 36-39: the four steps of a new bulk message.
class BroadcastComposerScreen extends StatefulWidget {
  const BroadcastComposerScreen({super.key});

  @override
  State<BroadcastComposerScreen> createState() =>
      _BroadcastComposerScreenState();
}

class _BroadcastComposerScreenState extends State<BroadcastComposerScreen> {
  int _step = 0;
  final TextEditingController _message = TextEditingController();

  String _stage = '';
  String _area = '';
  String _lastContact = '';
  bool _excludeOptOut = true;
  bool _excludeNotInterested = true;

  String _when = AppStrings.broadcastNow;
  String _sender = '';
  bool _attached = false;

  static const int _hourlyCap = 60;
  static const int _audienceCount = 214;

  int get _finishMinutes => (_audienceCount / _hourlyCap * 60).ceil();

  String get _finishLabel {
    final int hours = _finishMinutes ~/ 60;
    final int minutes = _finishMinutes % 60;
    if (hours == 0) {
      return '${AppStrings.broadcastFinishIn} $minutes دقيقة';
    }
    return '${AppStrings.broadcastFinishIn} $hours ساعة و$minutes دقيقة';
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<String?> _pick(String title, List<AppOption> options) =>
      showAppOptionSheet(context, title: title, options: options);

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.broadcastCompose,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.broadcastBarTitle,
            eyebrow: AppStrings.broadcastEyebrow,
            headline: AppStrings.broadcastComposeTitle,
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
                    AppSegmentedTabs(
                      labels: const <String>[
                        AppStrings.broadcastStepAudience,
                        AppStrings.broadcastStepMessage,
                        AppStrings.broadcastStepSchedule,
                        AppStrings.broadcastStepReview,
                      ],
                      index: _step,
                      onChanged: (int index) => setState(() => _step = index),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_step == 0)
                      ..._audienceStep()
                    else if (_step == 1)
                      ..._messageStep()
                    else if (_step == 2)
                      ..._schedule()
                    else
                      ..._review(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _audienceStep() {
    return <Widget>[
      AppPickerField(
        label: AppStrings.broadcastStage,
        value: _stage,
        hint: AppStrings.broadcastAny,
        onTap: () async {
          final String? value = await _pick(
            AppStrings.broadcastStage,
            const <AppOption>[
              AppOption(value: 'جديد', label: 'جديد'),
              AppOption(value: 'معاينة', label: 'معاينة'),
              AppOption(value: 'متابعة', label: 'متابعة'),
            ],
          );
          if (value != null) {
            setState(() => _stage = value);
          }
        },
      ),
      const SizedBox(height: AppSpacing.sm),
      AppPickerField(
        label: AppStrings.broadcastArea,
        value: _area,
        hint: AppStrings.broadcastAny,
        onTap: () async {
          final String? value = await _pick(
            AppStrings.broadcastArea,
            const <AppOption>[
              AppOption(value: 'التجمع الخامس', label: 'التجمع الخامس'),
              AppOption(value: 'العاصمة الإدارية', label: 'العاصمة الإدارية'),
              AppOption(value: 'الشيخ زايد', label: 'الشيخ زايد'),
            ],
          );
          if (value != null) {
            setState(() => _area = value);
          }
        },
      ),
      const SizedBox(height: AppSpacing.sm),
      AppPickerField(
        label: AppStrings.broadcastLastContact,
        value: _lastContact,
        hint: AppStrings.broadcastAny,
        onTap: () async {
          final String? value = await _pick(
            AppStrings.broadcastLastContact,
            const <AppOption>[
              AppOption(value: 'أسبوع', label: 'خلال أسبوع'),
              AppOption(value: 'شهر', label: 'خلال شهر'),
              AppOption(value: 'تلات شهور', label: 'خلال تلات شهور'),
            ],
          );
          if (value != null) {
            setState(() => _lastContact = value);
          }
        },
      ),
      const SizedBox(height: AppSpacing.sm),
      AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          children: <Widget>[
            _SwitchRow(
              label: AppStrings.broadcastExcludeOptOut,
              value: _excludeOptOut,
              onChanged: (bool value) => setState(() => _excludeOptOut = value),
            ),
            const SizedBox(height: 12),
            _SwitchRow(
              label: AppStrings.broadcastExcludeNotInterested,
              value: _excludeNotInterested,
              onChanged: (bool value) =>
                  setState(() => _excludeNotInterested = value),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      AppCard(
        color: AppColors.mintChip,
        child: Text(
          AppStrings.broadcastAudienceCount(_audienceCount),
          style: AppTypography.captionStrong.copyWith(
            fontSize: 12,
            color: AppColors.accent,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppPrimaryButton(
        label: AppStrings.broadcastNext,
        onPressed: () => setState(() => _step = 1),
      ),
    ];
  }

  List<Widget> _messageStep() {
    return <Widget>[
      AppTextField(
        label: AppStrings.broadcastMessage,
        controller: _message,
        hint: AppStrings.broadcastMessageHint,
        maxLines: 5,
        height: 120,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: <Widget>[
          for (final String variable in <String>[
            AppStrings.broadcastVarName,
            AppStrings.broadcastVarProject,
          ])
            GestureDetector(
              onTap: () {
                _message.text = '${_message.text}$variable';
                setState(() {});
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mintChip,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  variable,
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 10.5,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      AppOutlinedButton(
        label: _attached
            ? AppStrings.broadcastAttachmentDone
            : AppStrings.broadcastAttach,
        icon: Icons.attach_file_rounded,
        onPressed: () => setState(() => _attached = true),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(
        AppStrings.broadcastPreview,
        style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
      ),
      const SizedBox(height: AppSpacing.xs),
      AppCard(
        color: AppColors.background,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _message.text.isEmpty
                ? AppStrings.broadcastPreviewEmpty
                : _message.text,
            style: AppTypography.caption.copyWith(fontSize: 11.5),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppPrimaryButton(
        label: AppStrings.broadcastNext,
        onPressed: () => setState(() => _step = 2),
      ),
    ];
  }

  List<Widget> _schedule() {
    return <Widget>[
      AppPickerField(
        label: AppStrings.broadcastWhen,
        value: _when,
        hint: AppStrings.broadcastWhen,
        onTap: () async {
          final String? value = await _pick(
            AppStrings.broadcastWhen,
            const <AppOption>[
              AppOption(
                value: AppStrings.broadcastNow,
                label: AppStrings.broadcastNow,
              ),
              AppOption(value: 'بكرة 9:00 ص', label: 'بكرة 9:00 ص'),
              AppOption(value: 'بعد بكرة 10:00 ص', label: 'بعد بكرة 10:00 ص'),
            ],
          );
          if (value != null) {
            setState(() => _when = value);
          }
        },
      ),
      const SizedBox(height: AppSpacing.sm),
      AppPickerField(
        label: AppStrings.broadcastSender,
        value: _sender,
        hint: AppStrings.broadcastSenderHint,
        onTap: () async {
          final String? value = await _pick(
            AppStrings.broadcastSender,
            const <AppOption>[
              AppOption(value: 'رقم المبيعات', label: 'رقم المبيعات'),
              AppOption(value: 'رقم الفريق', label: 'رقم الفريق'),
            ],
          );
          if (value != null) {
            setState(() => _sender = value);
          }
        },
      ),
      const SizedBox(height: AppSpacing.sm),
      AppCard(
        color: AppColors.sandChip,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              AppStrings.broadcastProtection,
              style: AppTypography.captionStrong.copyWith(
                fontSize: 12,
                color: AppColors.sandText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              AppStrings.broadcastProtectionBody,
              style: AppTypography.caption.copyWith(
                fontSize: 10.5,
                color: AppColors.sandText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _finishLabel,
              style: AppTypography.captionStrong.copyWith(
                fontSize: 11,
                color: AppColors.sandText,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppPrimaryButton(
        label: AppStrings.broadcastNext,
        onPressed: () => setState(() => _step = 3),
      ),
    ];
  }

  List<Widget> _review() {
    return <Widget>[
      AppCard(
        child: Column(
          children: <Widget>[
            _ReviewRow(
              label: AppStrings.broadcastReviewAudience,
              value: AppStrings.broadcastAudienceCount(_audienceCount),
            ),
            _ReviewRow(
              label: AppStrings.broadcastReviewMessage,
              value: _message.text.isEmpty
                  ? AppStrings.broadcastMessageEmpty
                  : _message.text,
            ),
            _ReviewRow(
              label: AppStrings.broadcastReviewSender,
              value: _sender.isEmpty ? AppStrings.broadcastSenderHint : _sender,
            ),
            _ReviewRow(label: AppStrings.broadcastReviewWhen, value: _when),
            _ReviewRow(
              label: AppStrings.broadcastReviewProtection,
              value: _finishLabel,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      AppPrimaryButton(
        label: AppStrings.broadcastScheduleSend,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.broadcastScheduledToast)),
          );
          Navigator.of(context).pop();
        },
      ),
    ];
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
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
          child: Container(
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

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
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
