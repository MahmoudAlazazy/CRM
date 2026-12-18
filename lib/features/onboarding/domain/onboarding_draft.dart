import 'onboarding_enums.dart';
import 'team_member.dart';

/// Everything the user fills in across the seven setup steps.
///
/// Immutable: each step returns a copy with the fields it owns replaced.
class OnboardingDraft {
  const OnboardingDraft({
    this.ownerName = '',
    this.workEmail = '',
    this.phone = '',
    this.password = '',
    this.companyName = '',
    this.city = '',
    this.timezone = '',
    this.teamSize = '',
    this.branches = 0,
    this.workStart = '',
    this.workEnd = '',
    this.industry = OnboardingIndustry.realEstate,
    this.stages = const <String>[],
    this.whatsappLinked = false,
    this.team = const <TeamMember>[],
    this.goalAmount = '',
    this.goalDeals = '',
    this.goalViewings = '',
    this.goalSplit = GoalSplit.perAdvisor,
    this.assignmentMethod = AssignmentMethod.instant,
    this.lateReplyMinutes = '',
    this.lateReplyTarget = '',
    this.maxOpenChats = '',
    this.specialties = const <String>[],
    this.planCode = 'trial',
    this.planName = '',
    this.billingCycle = 'monthly',
  });

  final String ownerName;
  final String workEmail;
  final String phone;
  final String password;

  final String companyName;
  final String city;
  final String timezone;
  final String teamSize;
  final int branches;
  final String workStart;
  final String workEnd;

  final OnboardingIndustry industry;
  final List<String> stages;

  final bool whatsappLinked;
  final List<TeamMember> team;

  final String goalAmount;
  final String goalDeals;
  final String goalViewings;
  final GoalSplit goalSplit;

  final AssignmentMethod assignmentMethod;
  final String lateReplyMinutes;
  final String lateReplyTarget;
  final String maxOpenChats;

  /// What the company does inside its industry, picked from the suggestions.
  final List<String> specialties;

  /// The plan picked in the signup step; the trial is the default.
  final String planCode;
  final String planName;
  final String billingCycle;

  OnboardingDraft copyWith({
    String? ownerName,
    String? workEmail,
    String? phone,
    String? password,
    String? companyName,
    String? city,
    String? timezone,
    String? teamSize,
    int? branches,
    String? workStart,
    String? workEnd,
    OnboardingIndustry? industry,
    List<String>? stages,
    bool? whatsappLinked,
    List<TeamMember>? team,
    String? goalAmount,
    String? goalDeals,
    String? goalViewings,
    GoalSplit? goalSplit,
    AssignmentMethod? assignmentMethod,
    String? lateReplyMinutes,
    String? lateReplyTarget,
    String? maxOpenChats,
    List<String>? specialties,
    String? planCode,
    String? planName,
    String? billingCycle,
  }) {
    return OnboardingDraft(
      ownerName: ownerName ?? this.ownerName,
      workEmail: workEmail ?? this.workEmail,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      companyName: companyName ?? this.companyName,
      city: city ?? this.city,
      timezone: timezone ?? this.timezone,
      teamSize: teamSize ?? this.teamSize,
      branches: branches ?? this.branches,
      workStart: workStart ?? this.workStart,
      workEnd: workEnd ?? this.workEnd,
      industry: industry ?? this.industry,
      stages: stages ?? this.stages,
      whatsappLinked: whatsappLinked ?? this.whatsappLinked,
      team: team ?? this.team,
      goalAmount: goalAmount ?? this.goalAmount,
      goalDeals: goalDeals ?? this.goalDeals,
      goalViewings: goalViewings ?? this.goalViewings,
      goalSplit: goalSplit ?? this.goalSplit,
      assignmentMethod: assignmentMethod ?? this.assignmentMethod,
      lateReplyMinutes: lateReplyMinutes ?? this.lateReplyMinutes,
      lateReplyTarget: lateReplyTarget ?? this.lateReplyTarget,
      maxOpenChats: maxOpenChats ?? this.maxOpenChats,
      specialties: specialties ?? this.specialties,
      planCode: planCode ?? this.planCode,
      planName: planName ?? this.planName,
      billingCycle: billingCycle ?? this.billingCycle,
    );
  }
}
