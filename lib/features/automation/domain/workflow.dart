/// One step in a rule: the event, the condition, the actions.
class WorkflowStep {
  const WorkflowStep({
    required this.kind,
    required this.title,
    required this.detail,
  });

  /// 'لما' / 'لو' / 'اعمل'
  final String kind;
  final String title;
  final String detail;
}

/// One automation rule.
class WorkflowRule {
  const WorkflowRule({
    this.id = '',
    required this.name,
    required this.enabled,
    required this.runs,
    required this.steps,
  });

  /// The server row; empty on demo data.
  final String id;
  final String name;
  final bool enabled;
  final int runs;
  final List<WorkflowStep> steps;
}
