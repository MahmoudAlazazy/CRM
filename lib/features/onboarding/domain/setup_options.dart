import 'onboarding_enums.dart';

/// Choices offered by the setup steps: suggested stages, timezones, team
/// sizes and the people a late reply can be handed to.
class SetupOptions {
  const SetupOptions({
    required this.realEstateStages,
    required this.timezones,
    required this.teamSizes,
    required this.lateReplyTargets,
  });

  final List<String> realEstateStages;
  final List<String> timezones;
  final List<String> teamSizes;
  final List<String> lateReplyTargets;

  /// Suggested stages for an industry; empty when the industry has no
  /// suggestion and the team starts from scratch.
  List<String> stagesFor(OnboardingIndustry industry) {
    return industry == OnboardingIndustry.realEstate
        ? realEstateStages
        : const <String>[];
  }
}
