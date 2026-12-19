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
import '../../../core/widgets/app_page_header.dart';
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppPageHeader(
            barTitle: AppStrings.accountBarTitle,
            eyebrow: AppStrings.accountEyebrow,
            headline: AppStrings.myData,
            description: AppStrings.myDataBody,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: FutureBuilder<MyProfile>(
              future: _profile,
              builder: (
                BuildContext context,
                AsyncSnapshot<MyProfile> snapshot,
              ) {
                final MyProfile? profile = _current ?? snapshot.data;
                if (snapshot.hasError && profile == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.page),
                      child: Text(
                        AppStrings.myDataLoadFailed,
                        textAlign: TextAlign.center,
                        style: AppTypography.body,
                      ),
                    ),
                  );
                }
                if (profile == null) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return SingleChildScrollView(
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
                        child: Column(
                          children: <Widget>[
                            _Avatar(
                              name: profile.fullName,
                              bytes: _picture,
                              url: profile.avatarUrl,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              profile.fullName,
                              style: AppTypography.cardTitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              <String>[
                                profile.roleName,
                                profile.companyName,
                              ].where((String part) => part.isNotEmpty).join(' · '),
                              style: AppTypography.caption,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            TextButton.icon(
                              onPressed: _saving ? null : _pickPicture,
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                size: 18,
                              ),
                              label: const Text(AppStrings.myDataChangePhoto),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.bytes, required this.url});

  final String name;
  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final String initial = name.trim().isEmpty ? '؟' : name.trim()[0];
    final Widget fallback = Container(
      height: 72,
      width: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.mintTint,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: AppTypography.sectionTitle.copyWith(fontSize: 24),
      ),
    );
    if (bytes != null) {
      return ClipOval(
        child: Image.memory(
          bytes!,
          height: 72,
          width: 72,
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
            height: 72,
            width: 72,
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
