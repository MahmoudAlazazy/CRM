import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_choice_card.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/onboarding_enums.dart';
import '../domain/setup_options.dart';
import 'onboarding_labels.dart';
import 'whatsapp_screen.dart';
import 'widgets/specialty_picker.dart';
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
  late List<String> _specialties = widget.draft.specialties;
  final TextEditingController _search = TextEditingController();

  /// The suggestions the real-estate industry starts with.
  static const List<String> _suggestedSpecialties = <String>[
    'تطوير عقاري',
    'تسويق عقاري',
    'إدارة أملاك',
    'وساطة عقارية',
    'مقاولات',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSpecialty(String value) {
    setState(() {
      if (_specialties.contains(value)) {
        _specialties = <String>[..._specialties]..remove(value);
      } else {
        _specialties = <String>[..._specialties, value];
      }
    });
  }

  List<String> get _visibleSpecialties {
    final String query = _search.text.trim();
    final List<String> all = <String>[
      ..._suggestedSpecialties,
      for (final String picked in _specialties)
        if (!_suggestedSpecialties.contains(picked)) picked,
    ];
    if (query.isEmpty) return all;
    final List<String> matches = all
        .where((String item) => item.contains(query))
        .toList();
    if (matches.isEmpty || !all.contains(query)) {
      matches.add(query);
    }
    return matches;
  }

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
      specialties: _specialties,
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
        step: 3,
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
        SpecialtyPicker(
          controller: _search,
          options: _visibleSpecialties,
          selected: _specialties,
          onToggle: _toggleSpecialty,
          onQueryChanged: () => setState(() {}),
        ),
        if (_stages.isNotEmpty) StagesPreviewCard(stages: _stages),
      ],
    );
  }
}
