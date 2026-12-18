import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../domain/lead.dart';
import '../domain/pipeline.dart';
import 'lead_detail_screen.dart';
import 'pipeline_screen.dart';
import 'widgets/lead_card.dart';
import 'widgets/leads_filters.dart';
import 'widgets/leads_hero.dart';
import 'widgets/leads_results.dart';
import 'widgets/leads_search_field.dart';

/// Screen 3: the sales list.
class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  Future<List<Lead>>? _leads;

  /// The three filters, exactly as the server expects them. Null means «الكل».
  String? _stage;
  String? _stageLabel;
  String? _owner;
  String? _ownerLabel;
  String? _source;
  String? _sourceLabel;

  bool get _hasFilters => _stage != null || _owner != null || _source != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _leads ??= _load();
  }

  Future<List<Lead>> _load() => AppScope.of(context).getLeads(
        stage: _stage,
        owner: _owner,
        source: _source,
      );

  void _reload() {
    setState(() => _leads = _load());
  }

  void _clearFilters() {
    setState(() {
      _stage = null;
      _stageLabel = null;
      _owner = null;
      _ownerLabel = null;
      _source = null;
      _sourceLabel = null;
      _leads = _load();
    });
  }

  Future<void> _pickStage() async {
    final List<PipelineColumn> columns = await AppScope.of(context).getPipeline();
    final List<(String, String)> options = <(String, String)>[
      for (final PipelineColumn column in columns) (column.stage, column.stage),
    ];
    final String? picked = await _pickOption(
      title: AppStrings.filterStage,
      options: options,
      selected: _stage,
    );
    if (picked == null) return;
    setState(() {
      _stage = picked.isEmpty ? null : picked;
      _stageLabel = picked.isEmpty
          ? null
          : options.firstWhere((o) => o.$1 == picked).$2;
    });
    _reload();
  }

  Future<void> _pickOwner() async {
    final List<(String, String)> options = <(String, String)>[
      ('me', 'أنا'),
      ('unassigned', 'بدون مسؤول'),
    ];
    final String? picked = await _pickOption(
      title: AppStrings.filterOwner,
      options: options,
      selected: _owner,
    );
    if (picked == null) return;
    setState(() {
      _owner = picked.isEmpty ? null : picked;
      _ownerLabel = picked.isEmpty
          ? null
          : options.firstWhere((o) => o.$1 == picked).$2;
    });
    _reload();
  }

  Future<void> _pickSource() async {
    const List<(String, String)> options = <(String, String)>[
      ('website', 'الموقع'),
      ('whatsapp', 'واتساب'),
      ('facebook', 'فيسبوك'),
      ('instagram', 'إنستجرام'),
      ('referral', 'ترشيح'),
      ('walk_in', 'زيارة'),
      ('call', 'مكالمة'),
      ('manual', 'يدوي'),
    ];
    final String? picked = await _pickOption(
      title: AppStrings.filterSource,
      options: options,
      selected: _source,
    );
    if (picked == null) return;
    setState(() {
      _source = picked.isEmpty ? null : picked;
      _sourceLabel = picked.isEmpty
          ? null
          : options.firstWhere((o) => o.$1 == picked).$2;
    });
    _reload();
  }

  /// A sheet of choices plus «الكل», which clears that one filter.
  Future<String?> _pickOption({
    required String title,
    required List<(String, String)> options,
    required String? selected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Text(title, style: AppTypography.bodyStrong),
            ),
            ListTile(
              dense: true,
              title: Text(AppStrings.filterAll),
              trailing: selected == null
                  ? Icon(Icons.check_rounded, size: 18, color: AppColors.secondary)
                  : null,
              onTap: () => Navigator.of(sheet).pop(''),
            ),
            for (final (String value, String label) in options)
              ListTile(
                dense: true,
                title: Text(label),
                trailing: selected == value
                    ? Icon(Icons.check_rounded, size: 18, color: AppColors.secondary)
                    : null,
                onTap: () => Navigator.of(sheet).pop(value),
              ),
          ],
        ),
      ),
    );
  }

  void _openLead(Lead lead) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LeadDetailScreen(lead: lead)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppTopBar(
            title: AppStrings.leadsTitle,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            trailingIcon: Icons.view_kanban_outlined,
            onTrailing: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PipelineScreen()),
            ),
            roundedBottom: false,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const LeadsHero(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.sm,
                      AppSpacing.page,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const LeadsSearchField(),
                        const SizedBox(height: AppSpacing.xs),
                        LeadsFilters(
                          stageLabel: _stageLabel ?? AppStrings.filterStage,
                          ownerLabel: _ownerLabel ?? AppStrings.filterOwner,
                          sourceLabel: _sourceLabel ?? AppStrings.filterSource,
                          onStage: _pickStage,
                          onOwner: _pickOwner,
                          onSource: _pickSource,
                          onClear: _hasFilters ? _clearFilters : null,
                        ),
                        const SizedBox(height: 4),
                        FutureBuilder<List<Lead>>(
                          future: _leads,
                          builder:
                              (
                                BuildContext context,
                                AsyncSnapshot<List<Lead>> snapshot,
                              ) {
                                final List<Lead>? leads = snapshot.data;
                                if (leads == null) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      top: AppSpacing.xxl,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  );
                                }
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    LeadsResults(
                                      resultsLabel: AppStrings.resultsCount(
                                        ArabicDigits.of(leads.length),
                                      ),
                                    ),
                                    for (final Lead lead in leads)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xs,
                                        ),
                                        child: LeadCard(
                                          lead: lead,
                                          onTap: () => _openLead(lead),
                                        ),
                                      ),
                                  ],
                                );
                              },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppBottomNavBar(
            tabs: navTabsFor(AppScope.sessionOf(context).session),
            active: AppNavTab.leads,
            onSelect: (AppNavTab tab) =>
                openNavTab(context, tab, current: AppNavTab.leads),
          ),
        ],
      ),
    );
  }
}
