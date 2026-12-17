import '../../../../core/strings/app_strings.dart';
import '../domain/onboarding_enums.dart';

/// Arabic labels for the setup value objects. The single place that maps an
/// enum to the words shown on screen.
abstract final class OnboardingLabels {
  static String industry(OnboardingIndustry industry) {
    return switch (industry) {
      OnboardingIndustry.realEstate => AppStrings.industryRealEstate,
      OnboardingIndustry.clinics => AppStrings.industryClinics,
      OnboardingIndustry.education => AppStrings.industryEducation,
      OnboardingIndustry.other => AppStrings.industryOther,
    };
  }

  static String industrySubtitle(OnboardingIndustry industry) {
    return switch (industry) {
      OnboardingIndustry.realEstate => AppStrings.industryRealEstateSubtitle,
      OnboardingIndustry.clinics => AppStrings.industryClinicsSubtitle,
      OnboardingIndustry.education => AppStrings.industryEducationSubtitle,
      OnboardingIndustry.other => AppStrings.industryOtherSubtitle,
    };
  }

  static String assignment(AssignmentMethod method) {
    return switch (method) {
      AssignmentMethod.instant => AppStrings.assignmentInstant,
      AssignmentMethod.roundRobin => AppStrings.assignmentRoundRobin,
      AssignmentMethod.manual => AppStrings.assignmentManual,
      AssignmentMethod.leastBusy => AppStrings.assignmentLeastBusy,
    };
  }

  static String assignmentSubtitle(AssignmentMethod method) {
    return switch (method) {
      AssignmentMethod.instant => AppStrings.assignmentInstantSubtitle,
      AssignmentMethod.roundRobin => AppStrings.assignmentRoundRobinSubtitle,
      AssignmentMethod.manual => AppStrings.assignmentManualSubtitle,
      AssignmentMethod.leastBusy => AppStrings.assignmentLeastBusySubtitle,
    };
  }

  static String role(TeamRole role) {
    return switch (role) {
      TeamRole.manager => AppStrings.roleManager,
      TeamRole.advisor => AppStrings.roleAdvisor,
      TeamRole.assistant => AppStrings.roleAssistant,
    };
  }
}
