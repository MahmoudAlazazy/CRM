import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/app_info_panel.dart';
import '../../../../core/widgets/setup_header.dart';
import '../../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/setup_options.dart';
import 'team_screen.dart';
import 'widgets/whatsapp_link_card.dart';

/// Setup step 4 of 7: linking the company WhatsApp number.
class WhatsappScreen extends StatefulWidget {
  const WhatsappScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<WhatsappScreen> createState() => _WhatsappScreenState();
}

class _WhatsappScreenState extends State<WhatsappScreen> {
  late bool _isLinked = widget.draft.whatsappLinked;

  void _continue() {
    final OnboardingDraft draft = widget.draft.copyWith(
      whatsappLinked: _isLinked,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TeamScreen(draft: draft, options: widget.options),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      header: SetupHeader(
        step: 3,
        stepTitle: AppStrings.whatsappStepTitle,
        eyebrow: AppStrings.whatsappEyebrow,
        title: AppStrings.whatsappTitle,
        subtitle: AppStrings.whatsappSubtitle,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      footerLabel: AppStrings.continueAction,
      onFooter: _continue,
      children: <Widget>[
        WhatsappLinkCard(
          isLinked: _isLinked,
          onSimulate: () => setState(() => _isLinked = true),
        ),
        const AppInfoPanel(
          icon: Icons.shield_outlined,
          title: AppStrings.whatsappSafetyTitle,
          body: AppStrings.whatsappSafetyBody,
        ),
      ],
    );
  }
}
