import 'onboarding_enums.dart';

/// A team member added on the team step. Immutable value object.
class TeamMember {
  const TeamMember({
    required this.email,
    required this.role,
    required this.teamName,
  });

  final String email;
  final TeamRole role;
  final String teamName;
}
