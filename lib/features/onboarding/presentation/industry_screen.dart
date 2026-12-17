import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/app_choice_card.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/onboarding_enums.dart';
import '../domain/setup_options.dart';
import 'onboarding_labels.dart';
import 'whatsapp_screen.dart';
import 'widgets/stages_preview_card.dart';

/// Setup step 3 of 7: the industry, which decides the suggested stages.
class IndustryScreen extends StatefulWidget {
  const IndustryScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<IndustryScreen> createState() => _IndustryScreenState();
}

class _IndustryScreenState extends State<IndustryScreen> {
  late OnboardingIndustry _industry = widget.draft.industry;
  late List<String> _stages = widget.draft.stages.isEmpty
      ? widget.options.stagesFor(widget.draft.industry)
      : widget.draft.stages;

  static const List<IconData> _icons = <IconData>[
    Icons.apartment_rounded,
    Icons.health_and_safety_outlined,
    Icons.school_outlined,
    Icons.public_rounded,
  ];

  List<AppChoice> get _choices {
    return <AppChoice>[
      for (int index = 0; index < OnboardingIndustry.values.length; index++)
        AppChoice(
          value: OnboardingIndustry.values[index].name,
          icon: _icons[index],
          title: OnboardingLabels.industry(OnboardingIndustry.values[index]),
          subtitle: OnboardingLabels.industrySubtitle(
            OnboardingIndustry.values[index],
          ),
        ),
    ];
  }

  void _select(String value) {
    final OnboardingIndustry industry = OnboardingIndustry.values.firstWhere(
      (OnboardingIndustry item) => item.name == value,
    );
    setState(() {
      _industry = industry;
      _stages = widget.options.stagesFor(industry);
    });
  }

  void _continue() {
    final OnboardingDraft draft = widget.draft.copyWith(
      industry: _industry,
      stages: _stages,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WhatsappScreen(draft: draft, options: widget.options),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 2,
        stepTitle: AppStrings.industryStepTitle,
        eyebrow: AppStrings.industryEyebrow,
        title: AppStrings.industryTitle,
        subtitle: AppStrings.industrySubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.continueAction,
      onFooter: _continue,
      children: <Widget>[
        AppChoiceGrid(
          choices: _choices,
          selected: _industry.name,
          onSelected: _select,
        ),
        if (_stages.isNotEmpty) StagesPreviewCard(stages: _stages),
      ],
    );
  }
}
