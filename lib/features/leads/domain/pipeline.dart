import 'lead.dart';

/// One kanban column: a stage, its leads and the summed value.
class PipelineColumn {
  const PipelineColumn({
    required this.stage,
    required this.leads,
    required this.totalValueLabel,
  });

  final String stage;
  final List<Lead> leads;
  final String totalValueLabel;

  int get count => leads.length;
}
