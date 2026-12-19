/// One sales team: who leads it and who is in it.
class TeamMember {
  const TeamMember({
    required this.membershipId,
    required this.name,
    required this.roleName,
    this.isManager = false,
  });

  final String membershipId;
  final String name;
  final String roleName;
  final bool isManager;
}

class TeamSummary {
  const TeamSummary({
    required this.id,
    required this.name,
    required this.managerName,
    required this.members,
  });

  final String id;
  final String name;
  final String managerName;
  final List<TeamMember> members;

  int get memberCount => members.length;
}

/// A person who can be put in a team.
typedef TeamCandidate = ({String membershipId, String name});
