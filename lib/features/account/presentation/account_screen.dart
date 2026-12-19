import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/building_pattern.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../auth/domain/app_role.dart';
import '../../auth/domain/demo_account.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/my_profile.dart';
import 'profile_hub_sections.dart';
import 'my_data_screen.dart';
import 'widgets/theme_switcher.dart';

/// حسابي: the signed-in person on top, then one row per screen, the
/// appearance switch and signing out.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  /// The person's own record from the server: name, role and picture.
  Future<MyProfile?>? _profile;
  MyProfile? _current;
  Uint8List? _picture;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profile ??= _loadProfile();
  }

  Future<MyProfile?> _loadProfile() async {
    final Future<MyProfile> Function()? load =
        AppScope.of(context).loadMyProfile;
    if (load == null) return null;
    try {
      final MyProfile profile = await load();
      _current = profile;
      return profile;
    } catch (_) {
      return null;
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Edits one field of the person's own record on the server.
  Future<void> _edit({
    required String label,
    required String hint,
    required String value,
    required Future<MyProfile> Function(String value) save,
  }) async {
    final Map<String, String>? values = await askForValues(
      context,
      title: label,
      labels: <String>[label],
      hints: <String>[hint],
      initial: <String>[value],
    );
    final String? next = values?[label]?.trim();
    if (next == null || next.isEmpty || next == value) {
      return;
    }
    setState(() => _saving = true);
    try {
      final MyProfile saved = await save(next);
      if (!mounted) return;
      setState(() {
        _current = saved;
        _profile = Future<MyProfile?>.value(saved);
      });
      _say(AppStrings.myDataSaved);
    } catch (_) {
      if (!mounted) return;
      _say(AppStrings.myDataSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Picks a picture from the device and uploads it as the profile picture.
  Future<void> _changePhoto() async {
    final Future<String> Function(Uint8List bytes, String mimeType)? upload =
        AppScope.of(context).uploadMyAvatar;
    if (upload == null) {
      return;
    }
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 640,
      imageQuality: 88,
    );
    if (picked == null || !mounted) {
      return;
    }
    final Uint8List bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _saving = true;
      _picture = bytes;
    });
    try {
      final String url = await upload(bytes, picked.mimeType ?? 'image/jpeg');
      if (!mounted) return;
      final MyProfile? next = _current?.copyWith(avatarUrl: url);
      setState(() {
        _current = next;
        _profile = Future<MyProfile?>.value(next);
      });
      _say(AppStrings.myDataSaved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _picture = null);
      _say(AppStrings.myDataSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Opens بياناتي and reloads the header when the person comes back.
  Future<void> _openMyData() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext _) => const MyDataScreen()),
    );
    if (!mounted) return;
    setState(() => _profile = _loadProfile());
  }

  /// Ends the session on the server and returns to the login screen.
  Future<void> _signOut(BuildContext context) async {
    final SessionController session = AppScope.sessionOf(context);
    await session.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (BuildContext _) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);

    return PermissionGate(
      screen: AppScreen.account,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
          onSelect: (AppNavTab tab) => openNavTab(context, tab),
          active: AppNavTab.profile,
          tabs: navTabsFor(session.session),
        ),
        body: FutureBuilder<MyProfile?>(
          future: _profile,
          builder: (BuildContext context, AsyncSnapshot<MyProfile?> snapshot) {
            final DemoAccount? account = session.account;
            final MyProfile? profile = _current ?? snapshot.data;

            final String name = profile?.fullName ?? account?.name ?? '';
            final String line = profile != null
                ? '${profile.roleName} · ${profile.companyName}'
                : account == null
                ? AppStrings.accountSubtitle
                : '${session.role.label} · ${account.company}';

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _AccountHero(
                    name: name,
                    line: line,
                    initial: name.trim().isEmpty ? '؟' : name.trim()[0],
                    avatarUrl: profile?.avatarUrl,
                    bytes: _picture,
                    onTap: _openMyData,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.lg,
                      AppSpacing.page,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _SectionLabel(AppStrings.accountPersonal),
                        _NavRow(
                          icon: Icons.photo_camera_outlined,
                          label: AppStrings.accountChangePhoto,
                          tint: AppColors.mintTint,
                          foreground: AppColors.secondary,
                          onTap: _saving ? null : _changePhoto,
                        ),
                        _NavRow(
                          icon: Icons.person_outline_rounded,
                          label: AppStrings.myDataName,
                          tint: AppColors.mintTint,
                          foreground: AppColors.secondary,
                          onTap: _saving || profile == null
                              ? null
                              : () => _edit(
                                  label: AppStrings.myDataName,
                                  hint: 'الاسم الكامل',
                                  value: profile.fullName,
                                  save: (String value) => AppScope.of(
                                    context,
                                  ).updateMyProfile!(fullName: value),
                                ),
                        ),
                        _NavRow(
                          icon: Icons.alternate_email_rounded,
                          label: AppStrings.myDataEmail,
                          tint: AppColors.mintTint,
                          foreground: AppColors.secondary,
                          onTap: _saving || profile == null
                              ? null
                              : () => _edit(
                                  label: AppStrings.myDataEmail,
                                  hint: 'name@company.com',
                                  value: profile.email,
                                  save: (String value) => AppScope.of(
                                    context,
                                  ).updateMyProfile!(email: value),
                                ),
                        ),
                        for (final HubGroup group in visibleHubGroups(session))
                          ...<Widget>[
                            _SectionLabel(group.title),
                            for (final HubSection section in group.sections)
                              _NavRow(
                                icon: section.icon,
                                label: section.label,
                                tint: group.tint.color,
                                foreground: group.tint.foreground,
                                onTap: () => openHubSection(context, section),
                              ),
                          ],
                        _SectionLabel(AppStrings.accountAppearance),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(_rowRadius),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const ThemeSwitcher(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _NavRow(
                          icon: Icons.logout_rounded,
                          label: AppStrings.accountSignOut,
                          tint: AppColors.neutralTint,
                          foreground: AppColors.secondary,
                          onTap: () => _signOut(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Corner radius of every standalone row on this screen.
const double _rowRadius = 22;

/// The person at the top: big picture (or the first letter), the name under it
/// and the role with the company.
class _AccountHero extends StatelessWidget {
  const _AccountHero({
    required this.name,
    required this.line,
    required this.initial,
    required this.onTap,
    this.avatarUrl,
    this.bytes,
  });

  final String name;
  final String line;
  final String initial;
  final String? avatarUrl;
  final Uint8List? bytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.headerBottom,
      ),
      child: Stack(
        children: <Widget>[
          const Positioned(
            left: 0,
            bottom: 0,
            child: BuildingPattern(size: Size(196, 138)),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              topInset + AppSpacing.lg,
              AppSpacing.page,
              22,
            ),
            child: Column(
              children: <Widget>[
                GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    children: <Widget>[
                      _HeroAvatar(
                        initial: initial,
                        avatarUrl: avatarUrl,
                        bytes: bytes,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.heroTitle.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        line,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyOnPrimary.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar({required this.initial, this.avatarUrl, this.bytes});

  final String initial;
  final String? avatarUrl;
  final Uint8List? bytes;

  static const double _size = 78;

  @override
  Widget build(BuildContext context) {
    final Widget letter = Container(
      height: _size,
      width: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.textOnPrimary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: AppTypography.sectionTitle.copyWith(
          fontSize: 30,
          color: AppColors.primary,
        ),
      ),
    );

    final Uint8List? picked = bytes;
    if (picked != null) {
      return ClipOval(
        child: Image.memory(picked, height: _size, width: _size, fit: BoxFit.cover),
      );
    }
    final Future<Uint8List> Function(String path)? load =
        AppScope.of(context).loadAvatarBytes;
    final String? url = avatarUrl;
    if (url == null || url.isEmpty || load == null) {
      return letter;
    }

    return ClipOval(
      child: SizedBox(
        height: _size,
        width: _size,
        child: FutureBuilder<Uint8List>(
          future: load(url),
          builder: (BuildContext context, AsyncSnapshot<Uint8List> snapshot) {
            final Uint8List? bytes = snapshot.data;
            if (snapshot.hasError || bytes == null) {
              return letter;
            }
            return Image.memory(bytes, height: _size, width: _size, fit: BoxFit.cover);
          },
        ),
      ),
    );
  }
}

/// A thin small title over each group of rows.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, AppSpacing.md, 4, AppSpacing.xs),
      child: Text(
        title,
        style: AppTypography.caption.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// One standalone row: its icon in a light circle at the start edge, the label
/// and the arrow at the far edge.
class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    required this.tint,
    required this.foreground,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color tint;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(_rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(_rowRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_rowRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                  child: Icon(icon, size: 19, color: foreground),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(fontSize: 14.5),
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The groups this session may see: a tile needs its permission, and a group
/// with nothing left is dropped.
List<HubGroup> visibleHubGroups(SessionController session) {
  final List<HubGroup> groups = <HubGroup>[];
  for (final HubGroup group in profileHubGroups) {
    final List<HubSection> sections = group.sections
        .where(
          (HubSection section) =>
              section.permission == null || session.can(section.permission!),
        )
        .toList();
    if (sections.isEmpty) continue;
    groups.add(
      HubGroup(
        title: group.title,
        icon: group.icon,
        tint: group.tint,
        sections: sections,
      ),
    );
  }
  return groups;
}
