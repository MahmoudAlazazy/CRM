import '../../../../core/utils/arabic_digits.dart';
import '../lead.dart';
import '../leads_repository.dart';
import '../pipeline.dart';

/// Builds the kanban columns from the leads list.
class GetPipeline {
  const GetPipeline(this._repository);

  static const List<String> stageOrder = <String>[
    'جديد',
    'تم التواصل',
    'مؤهل',
    'معاينة',
    'تفاوض',
    'حجز',
    'تعاقد',
  ];

  final LeadsRepository _repository;

  Future<List<PipelineColumn>> call() async {
    final List<Lead> leads = await _repository.fetchPipelineLeads();
    return stageOrder.map((String stage) {
      final List<Lead> columnLeads = leads
          .where((Lead lead) => lead.pipelineStage == stage)
          .toList();
      final double total = columnLeads.fold<double>(
        0,
        (double sum, Lead lead) => sum + lead.budgetValue,
      );
      return PipelineColumn(
        stage: stage,
        leads: columnLeads,
        totalValueLabel: _moneyLabel(total),
      );
    }).toList();
  }

  String _moneyLabel(double millions) {
    if (millions == 0) {
      return '—';
    }
    final String value = millions == millions.roundToDouble()
        ? millions.toStringAsFixed(0)
        : millions.toStringAsFixed(1);
    return '${ArabicDigits.of(0).isEmpty ? '' : _toArabic(value)} مليون';
  }

  String _toArabic(String value) {
    const List<String> western = <String>[
      '0',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
    ];
    const List<String> arabic = <String>[
      '0',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
    ];
    final StringBuffer buffer = StringBuffer();
    for (final String char in value.split('')) {
      final int index = western.indexOf(char);
      buffer.write(index == -1 ? char : arabic[index]);
    }
    return buffer.toString();
  }
}
