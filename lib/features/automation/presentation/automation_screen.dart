import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_switch_row.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/di/app_scope.dart';
import '../data/api_workflows_repository.dart';
import '../data/mock_workflow_data.dart';
import '../domain/workflow.dart';

/// Guide screen: الأوتوميشن — the rules, the selected rule's steps and the
/// building blocks a rule is made of.
class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  int _selected = 0;
  late final List<bool> _enabled = <bool>[
    for (final WorkflowRule rule in MockWorkflowData.rules) rule.enabled,
  ];
  List<WorkflowRule> _rules = MockWorkflowData.rules;
  List<(String, String, String, String)> _runs =
      <(String, String, String, String)>[];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  /// Reads the company's rules and their run log from the server.
  Future<void> _load() async {
    final ApiWorkflowsRepository? repo = AppScope.of(context).workflows;
    if (repo == null) return;
    try {
      final List<WorkflowRule> rules = await repo.rules();
      final List<(String, String, String, String)> runs = await repo.runs();
      if (!mounted) return;
      setState(() {
        if (rules.isNotEmpty) {
          _rules = rules;
          _selected = _selected.clamp(0, rules.length - 1);
          _enabled
            ..clear()
            ..addAll(rules.map((WorkflowRule rule) => rule.enabled));
        }
        _runs = runs;
      });
    } catch (_) {
      // The demo rules stay on screen when the server cannot answer.
    }
  }

  Future<void> _toggle(int index, bool value) async {
    setState(() => _enabled[index] = value);
    final ApiWorkflowsRepository? repo = AppScope.of(context).workflows;
    final WorkflowRule rule = _rules[index];
    if (repo == null || rule.id.isEmpty) return;
    try {
      await repo.setEnabled(rule.id, value);
    } catch (_) {
      if (!mounted) return;
      setState(() => _enabled[index] = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نغيّر حالة القاعدة دلوقتي.')),
      );
    }
  }

  /// Adds a rule from the two templates the screen already offers.
  Future<void> _addRule() async {
    final ApiWorkflowsRepository? repo = AppScope.of(context).workflows;
    if (repo == null) return;
    final String? choice = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => SimpleDialog(
        title: const Text(AppStrings.automationAddStep),
        children: <Widget>[
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('lead.created'),
            child: const Text('ليد جديد → تعيين لسيلز + مهمة متابعة'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('lead.stage_changed'),
            child: const Text('مرحلة اتغيرت → مهمة متابعة'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop('lead.no_reply_days'),
            child: const Text('ليد من غير رد ٧ أيام → مهمة'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    final Map<String, String>? values = await askForValues(
      context,
      title: 'اسم القاعدة',
      labels: <String>['الاسم'],
      hints: <String>['مثال: متابعة الليدز الجديدة'],
    );
    final String name = (values?['الاسم'] ?? '').trim();
    if (name.isEmpty) return;
    final List<Map<String, Object?>> actions = switch (choice) {
      'lead.created' => <Map<String, Object?>>[
          <String, Object?>{'type': 'assign_owner', 'roleKey': 'sales'},
          <String, Object?>{'type': 'create_task', 'title': 'متابعة الليد الجديد', 'dueInDays': 1},
        ],
      'lead.stage_changed' => <Map<String, Object?>>[
          <String, Object?>{'type': 'create_task', 'title': 'متابعة بعد تغيير المرحلة', 'dueInDays': 1},
        ],
      _ => <Map<String, Object?>>[
          <String, Object?>{'type': 'create_task', 'title': 'متابعة ليد من غير رد', 'dueInDays': 1},
        ],
    };
    try {
      await repo.create(name: name, trigger: choice, actions: actions);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتضافت القاعدة على السيرفر.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف القاعدة دلوقتي.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final WorkflowRule rule = _rules[_selected.clamp(0, _rules.length - 1)];

    return PermissionGate(
      screen: AppScreen.automation,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.automationBarTitle,
            eyebrow: AppStrings.automationEyebrow,
            headline: AppStrings.automationTitle,
            description: AppStrings.automationBody,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      AppStrings.automationRules,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (
                            int i = 0;
                            i < _rules.length;
                            i++
                          ) ...<Widget>[
                            _RuleRow(
                              rule: _rules[i],
                              enabled: _enabled[i],
                              selected: i == _selected,
                              onChanged: (bool value) => _toggle(i, value),
                              onTap: () => setState(() => _selected = i),
                            ),
                            if (i != _rules.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.automationSelectedRule(rule.name),
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final WorkflowStep step in rule.steps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                          child: Row(
                            children: <Widget>[
                              AppStatusChip(
                                label: step.kind,
                                background: AppColors.mintTint,
                                foreground: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      step.title,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 11.5),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      step.detail,
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    AppOutlinedButton(
                      label: AppStrings.automationAddStep,
                      icon: Icons.add_rounded,
                      onPressed: _addRule,
                    ),
                    if (_runs.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'سجل التشغيل',
                        style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final (String name, String trigger, String status, String at)
                                in _runs) ...<Widget>[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${status == 'succeeded' ? 'نجحت' : 'فشلت'} · $at',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.automationTemplates,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final String template in MockWorkflowData.templates)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.fieldBorder,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  template,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 16,
                                color: AppColors.accent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    _Blocks(
                      title: AppStrings.automationStarts,
                      items: MockWorkflowData.triggers,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _Blocks(
                      title: AppStrings.automationConditions,
                      items: MockWorkflowData.conditions,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _Blocks(
                      title: AppStrings.automationActions,
                      items: MockWorkflowData.actions,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.rule,
    required this.enabled,
    required this.selected,
    required this.onChanged,
    required this.onTap,
  });

  final WorkflowRule rule;
  final bool enabled;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: selected ? AppColors.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    rule.name,
                    style: AppTypography.captionStrong.copyWith(
                      fontSize: 12,
                      color: selected
                          ? AppColors.accent
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.automationRuns(rule.runs),
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppSwitch(value: enabled, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _Blocks extends StatelessWidget {
  const _Blocks({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final String item in items)
                AppStatusChip(
                  label: item,
                  background: AppColors.neutralTint,
                  foreground: AppColors.textSecondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
