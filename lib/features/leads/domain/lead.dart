/// Sales pipeline stage of a lead.
enum LeadStage { contacted, newLead, viewing, negotiating }

/// A lead as shown in the sales list.
class Lead {
  const Lead({
    required this.id,
    required this.name,
    required this.initial,
    required this.unitSummary,
    required this.sourceAndOwner,
    required this.budget,
    required this.stage,
    this.pipelineStage = 'جديد',
    this.budgetValue = 0,
    this.daysInStage = 0,
  });

  final String id;
  final String name;
  final String initial;

  /// e.g. "شقة · التجمع الخامس".
  final String unitSummary;

  /// e.g. "من الموقع · عمر حسن".
  final String sourceAndOwner;

  /// e.g. "٤,٨ مليون ج.م".
  final String budget;

  final LeadStage stage;

  /// Column label in the kanban board.
  final String pipelineStage;

  /// Budget in millions, used to sum each column.
  final double budgetValue;

  /// How long the lead has been sitting in its current stage.
  final int daysInStage;
}
