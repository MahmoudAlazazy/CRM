import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_page_header.dart';
import '../domain/lead.dart';
import '../domain/pipeline.dart';
import 'widgets/pipeline_column_view.dart';

/// Kanban board of the sales stages.
class PipelineScreen extends StatefulWidget {
  const PipelineScreen({super.key});

  @override
  State<PipelineScreen> createState() => _PipelineScreenState();
}

class _PipelineScreenState extends State<PipelineScreen> {
  static const List<String> _lossReasons = <String>[
    'السعر عالي',
    'راح لمنافس',
    'ما بيردش',
    'مش مؤهل',
    'أجّل الشراء',
    'سبب تاني',
  ];

  Future<List<PipelineColumn>>? _columns;
  final Map<String, String> _moved = <String, String>{};
  final List<Lead> _lost = <Lead>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _columns ??= AppScope.of(context).getPipeline();
  }

  Future<void> _openCard(Lead lead, List<String> stages) async {
    final int index = stages.indexOf(_moved[lead.id] ?? lead.pipelineStage);
    final String? action = await showAppOptionSheet(
      context,
      title: lead.name,
      subtitle: '${lead.unitSummary} · ${lead.budget}',
      options: <AppOption>[
        if (index >= 0 && index + 1 < stages.length)
          AppOption(
            value: 'next',
            label: '${AppStrings.nextStage}: ${stages[index + 1]}',
            icon: Icons.chevron_left_rounded,
          ),
        if (index > 0)
          AppOption(
            value: 'prev',
            label: '${AppStrings.previousStage}: ${stages[index - 1]}',
            icon: Icons.chevron_right_rounded,
          ),
        const AppOption(
          value: 'lost',
          label: AppStrings.markLost,
          icon: Icons.do_not_disturb_on_outlined,
        ),
        const AppOption(
          value: 'chat',
          label: AppStrings.openChat,
          icon: Icons.chat_bubble_outline_rounded,
        ),
      ],
    );
    if (action == null || !mounted) {
      return;
    }
    if (action == 'next' && index + 1 < stages.length) {
      setState(() => _moved[lead.id] = stages[index + 1]);
    } else if (action == 'prev' && index > 0) {
      setState(() => _moved[lead.id] = stages[index - 1]);
    } else if (action == 'lost') {
      await _markLost(lead);
    }
  }

  Future<void> _markLost(Lead lead) async {
    final String? reason = await showAppOptionSheet(
      context,
      title: AppStrings.lossReasonTitle,
      subtitle: AppStrings.closeSubtitle,
      options: _lossReasons
          .map((String reason) => AppOption(value: reason, label: reason))
          .toList(),
      confirmLabel: AppStrings.markLost,
    );
    if (reason == null) {
      return;
    }
    setState(() {
      _lost.add(lead);
      _moved[lead.id] = AppStrings.lostStage;
    });
  }

  List<PipelineColumn> _apply(List<PipelineColumn> columns) {
    return columns.map((PipelineColumn column) {
      final List<Lead> leads = column.leads
          .where(
            (Lead lead) =>
                (_moved[lead.id] ?? lead.pipelineStage) == column.stage,
          )
          .toList();
      return PipelineColumn(
        stage: column.stage,
        leads: leads,
        totalValueLabel: column.totalValueLabel,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.pipeline,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.leadsBarTitle,
            eyebrow: AppStrings.leadsEyebrow,
            headline: AppStrings.pipelineTitle,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            trailingIcon: Icons.view_list_rounded,
            onTrailing: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: FutureBuilder<List<PipelineColumn>>(
                future: _columns,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<PipelineColumn>> snapshot,
                    ) {
                      final List<PipelineColumn>? data = snapshot.data;
                      if (data == null) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.secondary,
                          ),
                        );
                      }
                      final List<PipelineColumn> columns = _apply(data);
                      final List<String> stages = columns
                          .map((PipelineColumn column) => column.stage)
                          .toList();
                      return ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.sm,
                          AppSpacing.page,
                          AppSpacing.lg,
                        ),
                        children: <Widget>[
                          for (final PipelineColumn column in columns)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: AppSpacing.sm,
                              ),
                              child: PipelineColumnView(
                                column: column,
                                onCardTap: (Lead lead) =>
                                    _openCard(lead, stages),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.sm,
                            ),
                            child: PipelineColumnView(
                              column: PipelineColumn(
                                stage: AppStrings.lostStage,
                                leads: _lost,
                                totalValueLabel: '—',
                              ),
                            ),
                          ),
                        ],
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
