import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/onboarding_enums.dart';
import '../domain/setup_options.dart';
import 'assignment_screen.dart';
import 'widgets/goal_card_preview.dart';
import 'widgets/goal_split_card.dart';
import 'widgets/goal_summary_panel.dart';
import 'widgets/goal_target_card.dart';

/// Setup step 5 of 7: the month's goal and how it is split.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.draft.goalAmount,
  );
  late final TextEditingController _deals = TextEditingController(
    text: widget.draft.goalDeals,
  );
  late final TextEditingController _viewings = TextEditingController(
    text: widget.draft.goalViewings,
  );
  late GoalSplit _split = widget.draft.goalSplit;

  @override
  void initState() {
    super.initState();
    _amount.addListener(_refresh);
    _deals.addListener(_refresh);
    _viewings.addListener(_refresh);
  }

  @override
  void dispose() {
    _amount.dispose();
    _deals.dispose();
    _viewings.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  String _value(TextEditingController controller) {
    final String text = controller.text.trim();
    return text.isEmpty ? AppStrings.notSet : text;
  }

  String get _counts => '${_value(_deals)} · ${_value(_viewings)}';

  void _continue() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AssignmentScreen(
          draft: widget.draft.copyWith(
            goalAmount: _amount.text.trim(),
            goalDeals: _deals.text.trim(),
            goalViewings: _viewings.text.trim(),
            goalSplit: _split,
          ),
          options: widget.options,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 6,
        stepTitle: AppStrings.goalsStepTitle,
        eyebrow: AppStrings.goalsEyebrow,
        title: AppStrings.goalsTitle,
        subtitle: AppStrings.goalsSubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.goalsSave,
      onFooter: _continue,
      children: <Widget>[
        GoalTargetCard(amount: _amount, deals: _deals, viewings: _viewings),
        GoalSplitCard(
          selected: _split,
          onSelected: (GoalSplit split) => setState(() => _split = split),
        ),
        GoalSummaryPanel(amount: _value(_amount), counts: _counts),
        const GoalCardPreview(),
      ],
    );
  }
}
