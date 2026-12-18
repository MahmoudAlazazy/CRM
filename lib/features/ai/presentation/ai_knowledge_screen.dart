import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/di/app_scope.dart';
import '../data/api_knowledge_repository.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_page_header.dart';
import '../data/mock_ai_data.dart';
import '../domain/ai_models.dart';

/// Guide screen: قاعدة المعرفة — the files and answers the AI replies from.
class AiKnowledgeScreen extends StatefulWidget {
  const AiKnowledgeScreen({super.key});

  @override
  State<AiKnowledgeScreen> createState() => _AiKnowledgeScreenState();
}

class _AiKnowledgeScreenState extends State<AiKnowledgeScreen> {
  List<KnowledgeArticle> _articles = <KnowledgeArticle>[];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final ApiKnowledgeRepository? repo = AppScope.of(context).knowledge;
    if (repo == null) return;
    try {
      final List<KnowledgeArticle> rows = await repo.list();
      if (!mounted) return;
      setState(() => _articles = rows);
    } catch (_) {
      // The demo rows stay when the server cannot answer.
    }
  }

  /// Adds an article: the question the team keeps answering, and its answer.
  Future<void> _addArticle() async {
    final ApiKnowledgeRepository? repo = AppScope.of(context).knowledge;
    if (repo == null) return;
    final Map<String, String>? values = await askForValues(
      context,
      title: 'مقال جديد',
      labels: <String>['العنوان', 'المحتوى'],
      hints: <String>['مثال: مواعيد المعاينة', 'المواعيد من ١٠ ص إلى ٦ م…'],
    );
    final String title = (values?['العنوان'] ?? '').trim();
    final String body = (values?['المحتوى'] ?? '').trim();
    if (title.isEmpty || body.isEmpty) return;
    try {
      await repo.create(title: title, body: body);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتضاف المقال.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف المقال دلوقتي.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.aiKnowledge,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.aiBarTitle,
            eyebrow: AppStrings.aiEyebrow,
            headline: AppStrings.aiKnowledgeTitle,
            description: AppStrings.aiKnowledgeBody,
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
                    AppPrimaryButton(
                      label: 'مقال جديد',
                      icon: Icons.add_rounded,
                      onPressed: _addArticle,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.aiKnowledgeFiles,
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
                          for (final KnowledgeArticle article in _articles) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          article.title,
                                          style: AppTypography.captionStrong
                                              .copyWith(fontSize: 12),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          article.body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 10.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                    onPressed: () async {
                                      await AppScope.of(context)
                                          .knowledge
                                          ?.remove(article.id);
                                      await _load();
                                    },
                                  ),
                                ],
                              ),
                            ),
                            if (article != _articles.last)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                          if (_articles.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Text('مفيش مقالات لسه. ابدأ بمقال واحد.'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.aiKnowledgeQuestions,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final KnowledgeQuestion question
                        in MockAiData.questions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                question.question,
                                style: AppTypography.captionStrong.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                question.answer,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    const AppInfoPanel(
                      icon: Icons.alt_route_rounded,
                      title: AppStrings.aiKnowledgeFallback,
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

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file});

  final KnowledgeFile file;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Container(
            height: 34,
            width: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.mintTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.description_outlined,
              size: 17,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  file.name,
                  style: AppTypography.captionStrong.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  '${file.size} · ${file.uploadedAt}',
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle_rounded, size: 16, color: AppColors.accent),
        ],
      ),
    );
  }
}
