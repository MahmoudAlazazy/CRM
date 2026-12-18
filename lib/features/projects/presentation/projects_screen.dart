import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../domain/project.dart';
import 'units_screen.dart';
import '../../../core/widgets/safe_ratio.dart';

/// Guide screen: المشاريع — every project the company sells.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  Future<List<Project>>? _projects;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _projects ??= AppScope.of(context).getProjects();
  }

  /// Adds a project on the server, then reloads the list.
  Future<void> _newProject() async {
    final AppDependencies deps = AppScope.of(context);
    final Future<void> Function(String, String)? createProject = deps.createProject;
    if (createProject == null) return;
    final Map<String, String>? values = await askForValues(
      context,
      title: 'مشروع جديد',
      labels: <String>['اسم المشروع', 'المدينة'],
      hints: <String>['مثال: أبراج النيل', 'القاهرة'],
    );
    if (values == null || (values['اسم المشروع'] ?? '').isEmpty) return;
    try {
      await createProject(values['اسم المشروع']!, values['المدينة'] ?? '');
      if (!mounted) return;
      setState(() => _projects = AppScope.of(context).getProjects());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتضاف المشروع على السيرفر.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف المشروع دلوقتي.')),
      );
    }
  }

  /// Says plainly what the import still needs, instead of a button that does
  /// nothing when tapped.
  void _notReady(BuildContext context, String what) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(what),
        content: const Text(
          'استيراد المشاريع من Excel محتاج قارئ ملفات (باكدج xlsx) وشاشة مطابقة '
          'أعمدة قبل الحفظ. المشاريع نفسها بقت على السيرفر، فده اللي ناقص بس.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.projects,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppPageHero(
                eyebrow: AppStrings.projectsEyebrow,
                title: AppStrings.projectsTitle,
                subtitle: AppStrings.projectsSubtitle,
                actions: <Widget>[
                  AppRoundIconButton(
                    icon: Icons.chevron_left_rounded,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppPrimaryButton(
                      label: AppStrings.projectsNew,
                      icon: Icons.add_rounded,
                      onPressed: _newProject,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppOutlinedButton(
                      label: AppStrings.projectsImportExcel,
                      icon: Icons.upload_file_outlined,
                      onPressed: () => _notReady(context, 'استيراد المشاريع من Excel'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FutureBuilder<List<Project>>(
                      future: _projects,
                      builder:
                          (
                            BuildContext context,
                            AsyncSnapshot<List<Project>> snap,
                          ) {
                            final List<Project>? projects = snap.data;
                            if (projects == null) {
                              return Padding(
                                padding: const EdgeInsets.all(AppSpacing.xxl),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              );
                            }

                            return Column(
                              children: <Widget>[
                                for (final Project project in projects)
                                  _ProjectCard(
                                    project: project,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            UnitsScreen(project: project),
                                      ),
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
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(project.name, style: AppTypography.cardTitle),
                        const SizedBox(height: 2),
                        Text(
                          '${project.developer} · ${project.location}',
                          style: AppTypography.caption.copyWith(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        AppStrings.projectsMinPrice,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        AppStrings.money(project.minPrice),
                        style: AppTypography.captionStrong.copyWith(
                          fontSize: 12,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: safeShare(project.soldShare),
                  minHeight: AppSpacing.progressBarHeight,
                  backgroundColor: AppColors.progressTrack,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppStrings.projectsSoldShare} '
                '${(project.soldShare * 100).round()}%',
                style: AppTypography.caption.copyWith(fontSize: 10),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  _Count(
                    label: AppStrings.projectsAvailable,
                    value: project.availableUnits,
                    color: AppColors.accent,
                  ),
                  _Count(
                    label: AppStrings.projectsReserved,
                    value: project.reservedUnits,
                    color: AppColors.sandText,
                  ),
                  _Count(
                    label: AppStrings.projectsSold,
                    value: project.soldUnits,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$value',
            style: AppTypography.cardTitle.copyWith(fontSize: 14, color: color),
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
