import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/open_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_settings_row.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../auth/domain/app_permission.dart';
import '../../auth/presentation/session_controller.dart';
import 'settings_audit_screen.dart';
import 'settings_billing_screen.dart';
import 'settings_channels_screen.dart';
import 'settings_fields_screen.dart';
import 'settings_notifications_screen.dart';
import 'settings_replies_screen.dart';
import 'settings_roles_screen.dart';
import 'settings_routing_screen.dart';
import 'settings_staff_screen.dart';
import 'settings_stages_screen.dart';

/// Guide screen: الإعدادات — company details and the eleven settings sections.
class SettingsCompanyScreen extends StatefulWidget {
  const SettingsCompanyScreen({super.key});

  @override
  State<SettingsCompanyScreen> createState() => _SettingsCompanyScreenState();
}

class _SettingsCompanyScreenState extends State<SettingsCompanyScreen> {
  Uint8List? _logo;
  List<(String, String)> _branches = <(String, String)>[];
  bool _loading = true;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The scope is only reachable once the dependencies are in place.
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final AppDependencies deps = AppScope.of(context);
    final Uint8List? logo = await deps.loadLogo?.call();
    final List<(String, String)> branches =
        await deps.loadBranches?.call() ?? <(String, String)>[];
    if (!mounted) return;
    setState(() {
      _logo = logo;
      _branches = branches;
      _loading = false;
    });
  }

  Future<void> _changeLogo() async {
    final AppDependencies deps = AppScope.of(context);
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 88,
    );
    if (picked == null) return;
    final Uint8List bytes = await picked.readAsBytes();
    try {
      await deps.uploadLogo?.call(bytes);
      if (!mounted) return;
      setState(() => _logo = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نرفع الشعار دلوقتي.')),
      );
    }
  }

  Future<void> _addBranch() async {
    final AppDependencies deps = AppScope.of(context);
    final Map<String, String>? values = await askForValues(
      context,
      title: 'إضافة فرع',
      labels: <String>['اسم الفرع'],
      hints: <String>['مثال: فرع سوهاج'],
    );
    if (values == null || (values['اسم الفرع'] ?? '').isEmpty) return;
    try {
      await deps.addBranch?.call(values['اسم الفرع']!);
      await _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف الفرع دلوقتي.')),
      );
    }
  }

  Future<void> _removeBranch(String id) async {
    try {
      await AppScope.of(context).deleteBranch?.call(id);
      await _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نحذف الفرع دلوقتي.')),
      );
    }
  }

  static const List<(IconData, AppScreen, String, String)>
  _sections = <(IconData, AppScreen, String, String)>[
    (
      Icons.business_outlined,
      AppScreen.settingsCompany,
      AppStrings.settingsCompany,
      'البيانات الأساسية',
    ),
    (
      Icons.groups_outlined,
      AppScreen.settingsStaff,
      AppStrings.settingsStaff,
      'المستخدمين والفرق',
    ),
    (
      Icons.admin_panel_settings_outlined,
      AppScreen.settingsRoles,
      AppStrings.settingsRoles,
      'مين يقدر يعمل إيه',
    ),
    (
      Icons.link_rounded,
      AppScreen.settingsChannels,
      AppStrings.settingsChannels,
      'أرقام واتساب والقنوات',
    ),
    (
      Icons.alt_route_rounded,
      AppScreen.settingsRouting,
      AppStrings.settingsRouting,
      'توزيع الليدز',
    ),
    (
      Icons.view_kanban_outlined,
      AppScreen.settingsStages,
      AppStrings.settingsStages,
      'مراحل العميل',
    ),
    (
      Icons.tune_rounded,
      AppScreen.settingsFields,
      AppStrings.settingsFields,
      'حقول زيادة للعميل',
    ),
    (
      Icons.quickreply_outlined,
      AppScreen.settingsReplies,
      AppStrings.settingsReplies,
      'ردود وتاسكات',
    ),
    (
      Icons.notifications_none_rounded,
      AppScreen.settingsNotifications,
      AppStrings.settingsNotifications,
      'تنبيهات الفريق',
    ),
    (
      Icons.history_rounded,
      AppScreen.settingsAudit,
      AppStrings.settingsAudit,
      'مين عمل إيه',
    ),
    (
      Icons.workspace_premium_outlined,
      AppScreen.settingsBilling,
      AppStrings.settingsBilling,
      'الباقة والفواتير',
    ),
  ];


  /// The screen behind a section row. Kept next to the list so a new section
  /// cannot be added without a destination.
  static WidgetBuilder _builderFor(AppScreen screen) {
    switch (screen) {
      case AppScreen.settingsStaff:
        return (_) => const SettingsStaffScreen();
      case AppScreen.settingsRoles:
        return (_) => const SettingsRolesScreen();
      case AppScreen.settingsChannels:
        return (_) => const SettingsChannelsScreen();
      case AppScreen.settingsRouting:
        return (_) => const SettingsRoutingScreen();
      case AppScreen.settingsStages:
        return (_) => const SettingsStagesScreen();
      case AppScreen.settingsFields:
        return (_) => const SettingsFieldsScreen();
      case AppScreen.settingsReplies:
        return (_) => const SettingsRepliesScreen();
      case AppScreen.settingsNotifications:
        return (_) => const SettingsNotificationsScreen();
      case AppScreen.settingsAudit:
        return (_) => const SettingsAuditScreen();
      case AppScreen.settingsBilling:
        return (_) => const SettingsBillingScreen();
      case AppScreen.settingsCompany:
        return (_) => const SettingsCompanyScreen();
      default:
        return (_) => const SettingsCompanyScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);
    final List<(IconData, AppScreen, String, String)> sections = _sections
        .where(((IconData, AppScreen, String, String) section) {
          final AppPermission? needed = section.$2.permission;
          return needed == null || session.can(needed);
        })
        .toList();
    return PermissionGate(
      screen: AppScreen.settingsCompany,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsCompanyHeadline,
            description: AppStrings.settingsBody,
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
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(
                        children: <Widget>[
                          Container(
                            height: 44,
                            width: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.mintTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _logo == null
                                ? Icon(
                                    Icons.apartment_rounded,
                                    size: 20,
                                    color: AppColors.secondary,
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      _logo!,
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              _logo == null ? 'مفيش شعار للشركة' : 'شعار الشركة',
                              style: AppTypography.bodyStrong.copyWith(fontSize: 13),
                            ),
                          ),
                          TextButton(
                            onPressed: _changeLogo,
                            child: const Text('تغيير الشعار'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'الفروع',
                                  style: AppTypography.bodyStrong.copyWith(fontSize: 13),
                                ),
                              ),
                              TextButton(
                                onPressed: _addBranch,
                                child: const Text('إضافة فرع'),
                              ),
                            ],
                          ),
                          if (_loading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text('بنجيب الفروع…'),
                            )
                          else if (_branches.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text('مفيش فروع مضافة.'),
                            )
                          else
                            for (final (String id, String label) in _branches)
                              Row(
                                children: <Widget>[
                                  Expanded(child: Text(label)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                    onPressed: () => _removeBranch(id),
                                  ),
                                ],
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _Field(
                            label: AppStrings.settingsName,
                            value: 'سكنا للتطوير العقاري',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsFieldLabel,
                            value: 'عقارات',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsTimezone,
                            value: 'القاهرة',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsLanguage,
                            value: 'العربية',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsWorkHours,
                            value: '10 الصبح — 6 بالليل',
                          ),
                          const SizedBox(height: 8),
                          _Field(
                            label: AppStrings.settingsHolidays,
                            value: 'الجمعة',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.settingsSections,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (
                            int i = 0;
                            i < sections.length;
                            i++
                          )
                            if (sections[i].$2 != AppScreen.settingsCompany)
                              ...<Widget>[
                            AppSettingsRow(
                              icon: sections[i].$1,
                              title: sections[i].$3,
                              subtitle: sections[i].$4,
                              trailing: Icon(
                                Icons.chevron_left_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              onTap: () => openScreen(
                                context,
                                sections[i].$2,
                                _builderFor(sections[i].$2),
                              ),
                            ),
                            if (i != sections.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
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

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}
