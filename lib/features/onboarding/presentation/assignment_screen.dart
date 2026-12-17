import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/app_choice_card.dart';
import '../../../../core/widgets/app_info_panel.dart';
import '../../../../core/widgets/app_option_sheet.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/onboarding_enums.dart';
import '../domain/setup_options.dart';
import 'onboarding_labels.dart';
import 'ready_screen.dart';
import 'widgets/chat_limit_card.dart';
import 'widgets/late_reply_card.dart';

/// Setup step 6 of 7: how new customers reach the team.
class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({
    required this.draft,
    required this.options,
    super.key,
  });

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  late final TextEditingController _minutes = TextEditingController(
    text: widget.draft.lateReplyMinutes,
  );
  late final TextEditingController _maxChats = TextEditingController(
    text: widget.draft.maxOpenChats,
  );

  late AssignmentMethod _method = widget.draft.assignmentMethod;
  late String _lateTarget = widget.draft.lateReplyTarget;

  static const List<IconData> _icons = <IconData>[
    Icons.bolt_rounded,
    Icons.autorenew_rounded,
    Icons.person_outline_rounded,
    Icons.work_outline_rounded,
  ];

  @override
  void dispose() {
    _minutes.dispose();
    _maxChats.dispose();
    super.dispose();
  }

  List<AppChoice> get _choices {
    return <AppChoice>[
      for (int index = 0; index < AssignmentMethod.values.length; index++)
        AppChoice(
          value: AssignmentMethod.values[index].name,
          icon: _icons[index],
          title: OnboardingLabels.assignment(AssignmentMethod.values[index]),
          subtitle: OnboardingLabels.assignmentSubtitle(
            AssignmentMethod.values[index],
          ),
        ),
    ];
  }

  void _select(String value) {
    setState(() {
      _method = AssignmentMethod.values.firstWhere(
        (AssignmentMethod item) => item.name == value,
      );
    });
  }

  Future<void> _pickLateTarget() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.assignmentLateTargetSheet,
      selectedValue: _lateTarget,
      options: widget.options.lateReplyTargets
          .map((String name) => AppOption(value: name, label: name))
          .toList(),
    );
    if (value != null) {
      setState(() => _lateTarget = value);
    }
  }

  void _continue() {
    final OnboardingDraft draft = widget.draft.copyWith(
      assignmentMethod: _method,
      lateReplyMinutes: _minutes.text.trim(),
      lateReplyTarget: _lateTarget,
      maxOpenChats: _maxChats.text.trim(),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReadyScreen(draft: draft, options: widget.options),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 6,
        stepTitle: AppStrings.assignmentStepTitle,
        eyebrow: AppStrings.assignmentEyebrow,
        title: AppStrings.assignmentTitle,
        subtitle: AppStrings.assignmentSubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.continueAction,
      onFooter: _continue,
      children: <Widget>[
        AppChoiceGrid(
          choices: _choices,
          selected: _method.name,
          onSelected: _select,
        ),
        LateReplyCard(
          minutesController: _minutes,
          target: _lateTarget,
          onPickTarget: _pickLateTarget,
        ),
        ChatLimitCard(controller: _maxChats),
        const AppInfoPanel(
          icon: Icons.info_outline_rounded,
          title: AppStrings.assignmentNote,
        ),
      ],
    );
  }
}
