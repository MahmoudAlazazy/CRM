import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import '../data/pending_company_extras.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/app_option_sheet.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/setup_options.dart';
import 'industry_screen.dart';
import 'widgets/company_details_card.dart';
import 'widgets/company_logo_card.dart';
import 'widgets/company_schedule_card.dart';

/// Setup step 2 of 7: the company profile.
class CompanyScreen extends StatefulWidget {
  const CompanyScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.companyName,
  );
  late final TextEditingController _city = TextEditingController(
    text: widget.draft.city,
  );
  late final TextEditingController _from = TextEditingController(
    text: widget.draft.workStart,
  );
  late final TextEditingController _to = TextEditingController(
    text: widget.draft.workEnd,
  );

  late String _timezone = widget.draft.timezone;
  late String _teamSize = widget.draft.teamSize;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _pickTimezone() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.companyTimezoneSheet,
      selectedValue: _timezone,
      options: widget.options.timezones
          .map((String zone) => AppOption(value: zone, label: zone))
          .toList(),
    );
    if (value != null) {
      setState(() => _timezone = value);
    }
  }

  Future<void> _pickTeamSize() async {
    final String? value = await showAppOptionSheet(
      context,
      title: AppStrings.companyTeamSizeSheet,
      selectedValue: _teamSize,
      options: widget.options.teamSizes
          .map((String size) => AppOption(value: size, label: size))
          .toList(),
    );
    if (value != null) {
      setState(() => _teamSize = value);
    }
  }

  void _continue() {
    final OnboardingDraft draft = widget.draft.copyWith(
      companyName: _name.text.trim(),
      city: _city.text.trim(),
      timezone: _timezone,
      teamSize: _teamSize,
      workStart: _from.text.trim(),
      workEnd: _to.text.trim(),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IndustryScreen(draft: draft, options: widget.options),
      ),
    );
  }

  Uint8List? _logo;
  int _branches = 1;

  Future<void> _pickLogo() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 88,
    );
    if (picked == null) {
      return;
    }
    final Uint8List bytes = await picked.readAsBytes();
    if (!mounted) {
      return;
    }
    setState(() => _logo = bytes);
    await PendingCompanyExtras.saveLogo(bytes);
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 2,
        stepTitle: AppStrings.companyStepTitle,
        eyebrow: AppStrings.companyEyebrow,
        title: AppStrings.companyTitle,
        subtitle: AppStrings.companySubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.continueAction,
      onFooter: _continue,
      children: <Widget>[
        CompanyLogoCard(
          hasLogo: _logo != null,
          preview: _logo,
          onPick: _pickLogo,
        ),
        CompanyDetailsCard(
          nameController: _name,
          cityController: _city,
          timezone: _timezone,
          teamSize: _teamSize,
          onPickTimezone: _pickTimezone,
          onPickTeamSize: _pickTeamSize,
          onAddBranch: () {
            setState(() => _branches += 1);
            PendingCompanyExtras.saveBranches(_branches);
          },
        ),
        CompanyScheduleCard(fromController: _from, toController: _to),
      ],
    );
  }
}
