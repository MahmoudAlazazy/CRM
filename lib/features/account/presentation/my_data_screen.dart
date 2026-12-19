import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/building_pattern.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../domain/my_profile.dart';

/// Guide screen: بياناتي — the person's own name, number, address and picture.
class MyDataScreen extends StatefulWidget {
  const MyDataScreen({super.key});

  @override
  State<MyDataScreen> createState() => _MyDataScreenState();
}

class _MyDataScreenState extends State<MyDataScreen> {
  Future<MyProfile>? _profile;
  MyProfile? _current;
  Uint8List? _picture;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profile ??= _load();
  }

  Future<MyProfile> _load() async {
    final MyProfile profile =
        await (AppScope.of(context).loadMyProfile?.call() ??
            Future<MyProfile>.error(StateError('no profile')));
    _current = profile;
    return profile;
  }

  void _say(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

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
        _profile = Future<MyProfile>.value(saved);
      });
      _say(AppStrings.myDataSaved);
    } catch (_) {
      if (!mounted) return;
      _say(AppStrings.myDataSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickPicture() async {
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
      setState(() {
        _current = _current?.copyWith(avatarUrl: url);
        _profile = Future<MyProfile>.value(_current!);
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

  Future<void> _changePassword() async {
    final Future<void> Function(String current, String next)? change =
        AppScope.of(context).changeMyPassword;
    if (change == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.myDataPassword,
      labels: <String>[
        AppStrings.myDataCurrentPassword,
        AppStrings.myDataNewPassword,
      ],
      hints: const <String>['••••••••', '٨ حروف على الأقل'],
      confirmLabel: AppStrings.myDataSave,
    );
    final String current = values?[AppStrings.myDataCurrentPassword] ?? '';
    final String next = values?[AppStrings.myDataNewPassword] ?? '';
    if (current.isEmpty || next.length < 8) {
      return;
    }
    setState(() => _saving = true);
    try {
      await change(current, next);
      if (!mounted) return;
      _say(AppStrings.myDataPasswordChanged);
    } catch (_) {
      if (!mounted) return;
      _say(AppStrings.myDataPasswordFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<MyProfile>(
        future: _profile,
        builder: (
          BuildContext context,
          AsyncSnapshot<MyProfile> snapshot,
        ) {
          final MyProfile? profile = _current ?? snapshot.data;
          final bool failed = snapshot.hasError && profile == null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTopBar(
                title: AppStrings.accountBarTitle,
                leadingIcon: Icons.chevron_left_rounded,
                onLeading: () => Navigator.of(context).maybePop(),
              ),
              if (profile != null)
                _ProfileBand(
                  name: profile.fullName,
                  line: <String>[
                    profile.roleName,
                    profile.companyName,
                  ].where((String part) => part.isNotEmpty).join(' · '),
                  bytes: _picture,
                  url: profile.avatarUrl,
                  onChangePhoto: _saving ? null : _pickPicture,
                ),
              Expanded(
                child: failed
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.page),
                          child: Text(
                            AppStrings.myDataLoadFailed,
                            textAlign: TextAlign.center,
                            style: AppTypography.body,
                          ),
                        ),
                      )
                    : profile == null
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.md,
                          AppSpacing.page,
                          AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: Column(
                          children: <Widget>[
                            _Field(
                              label: AppStrings.myDataName,
                              value: profile.fullName,
                              onTap: _saving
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
                            Divider(
                              height: 1,
                              color: AppColors.divider,
                            ),
                            _Field(
                              label: AppStrings.myDataPhone,
                              value: profile.phone,
                              ltr: true,
                              onTap: _saving
                                  ? null
                                  : () => _edit(
                                      label: AppStrings.myDataPhone,
                                      hint: '01xxxxxxxxx',
                                      value: profile.phone,
                                      save: (String value) => AppScope.of(
                                        context,
                                      ).updateMyProfile!(phone: value),
                                    ),
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.divider,
                            ),
                            _Field(
                              label: AppStrings.myDataEmail,
                              value: profile.email,
                              ltr: true,
                              onTap: _saving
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
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppPrimaryButton(
                        label: AppStrings.myDataPassword,
                        icon: Icons.lock_outline_rounded,
                        onPressed: _saving ? null : _changePassword,
                      ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The person at the top: the picture, the name, the role with the company
/// and the button that changes the picture, all inside the coloured header.
class _ProfileBand extends StatelessWidget {
  const _ProfileBand({
    required this.name,
    required this.line,
    required this.bytes,
    required this.url,
    required this.onChangePhoto,
  });

  final String name;
  final String line;
  final Uint8List? bytes;
  final String? url;
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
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
            child: BuildingPattern(size: Size(186, 104)),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              26,
            ),
            child: Column(
              children: <Widget>[
                _Avatar(name: name, bytes: bytes, url: url),
                const SizedBox(height: 10),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heroTitle.copyWith(fontSize: 22),
                ),
                if (line.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    line,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyOnPrimary.copyWith(fontSize: 12),
                  ),
                ],
                const SizedBox(height: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onChangePhoto,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.textOnPrimary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: AppColors.textOnPrimary.withValues(alpha: 0.34),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.photo_camera_outlined,
                            size: 14,
                            color: AppColors.textOnPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppStrings.myDataChangePhoto,
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 11.5,
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.name,
    required this.bytes,
    required this.url,
  });

  final String name;
  final Uint8List? bytes;
  final String? url;

  static const double size = 78;

  @override
  Widget build(BuildContext context) {
    final String initial = name.trim().isEmpty ? '؟' : name.trim()[0];
    final Widget fallback = Container(
      height: size,
      width: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.textOnPrimary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: AppTypography.sectionTitle.copyWith(
          fontSize: size * 0.38,
          color: AppColors.primary,
        ),
      ),
    );
    if (bytes != null) {
      return ClipOval(
        child: Image.memory(
          bytes!,
          height: size,
          width: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final Future<Uint8List> Function(String path)? load =
        AppScope.of(context).loadAvatarBytes;
    if (url == null || url!.isEmpty || load == null) {
      return fallback;
    }
    return FutureBuilder<Uint8List>(
      future: load(url!),
      builder: (BuildContext context, AsyncSnapshot<Uint8List> snapshot) {
        if (snapshot.hasError || snapshot.data == null) {
          return fallback;
        }
        return ClipOval(
          child: Image.memory(
            snapshot.data!,
            height: size,
            width: size,
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    required this.onTap,
    this.ltr = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 84,
              child: Text(
                label,
                style: AppTypography.caption.copyWith(fontSize: 11),
              ),
            ),
            Expanded(
              child: Directionality(
                textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
                child: Text(
                  value.isEmpty ? '—' : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyStrong.copyWith(fontSize: 13),
                ),
              ),
            ),
            Icon(
              Icons.edit_outlined,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
