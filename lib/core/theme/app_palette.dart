import 'package:material_ui/material_ui.dart';

/// The three looks the app ships with.
enum AppThemeId { burgundy, graphite, sky, skyDark, green }

/// A complete colour set for one look.
///
/// Widgets read this from the theme (`AppPalette.of(context)`), never from a
/// hard-coded constant, so switching the look repaints the whole app.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.id,
    required this.label,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.mint,
    required this.gold,
    required this.surface,
    required this.background,
    required this.border,
    required this.divider,
    required this.infoRow,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnPrimary,
    required this.textOnPrimaryMuted,
    required this.neutralTint,
    required this.mintTint,
    required this.mintChip,
    required this.sandTint,
    required this.sandChip,
    required this.blueTint,
    required this.purpleTint,
    required this.navPill,
    required this.progressTrack,
    required this.sandText,
    required this.blueText,
    required this.purpleText,
    required this.headerChip,
    required this.headerDivider,
    required this.headerSegment,
    required this.headerButton,
    required this.illustrationLine,
    required this.danger,
    required this.dangerTint,
  });

  final AppThemeId id;
  final String label;

  final Color primary;
  final Color secondary;
  final Color accent;
  final Color mint;
  final Color gold;

  final Color surface;
  final Color background;
  final Color border;
  final Color divider;
  final Color infoRow;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textOnPrimary;
  final Color textOnPrimaryMuted;

  final Color neutralTint;
  final Color mintTint;
  final Color mintChip;
  final Color sandTint;
  final Color sandChip;
  final Color blueTint;
  final Color purpleTint;
  final Color navPill;
  final Color progressTrack;

  final Color sandText;
  final Color blueText;
  final Color purpleText;

  final Color headerChip;
  final Color headerDivider;
  final Color headerSegment;
  final Color headerButton;
  final Color illustrationLine;

  final Color danger;
  final Color dangerTint;

  static const AppPalette burgundy = AppPalette(
    id: AppThemeId.burgundy,
    label: 'برجاندي',
    primary: Color(0xFF6E1D2F),
    secondary: Color(0xFF8E2A3E),
    accent: Color(0xFF8E2A3E),
    mint: Color(0xFFF7ECEE),
    gold: Color(0xFFD9A05B),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFFBF5F2),
    border: Color(0xFFEBD9DC),
    divider: Color(0xFFF2E6E8),
    infoRow: Color(0xFFF7EDEF),
    textPrimary: Color(0xFF3A1018),
    textSecondary: Color(0xFF7A5A60),
    textMuted: Color(0xFF8A6A70),
    textOnPrimary: Color(0xFFFFFFFF),
    textOnPrimaryMuted: Color(0xFFEED6DA),
    neutralTint: Color(0xFFF1EDEC),
    mintTint: Color(0xFFF6E9EC),
    mintChip: Color(0xFFF6E9EC),
    sandTint: Color(0xFFFBEFDC),
    sandChip: Color(0xFFFBEFDC),
    blueTint: Color(0xFFE8EEF5),
    purpleTint: Color(0xFFEFE9F1),
    navPill: Color(0xFFF3DFE3),
    progressTrack: Color(0xFFE7D2D6),
    sandText: Color(0xFF8A6A1F),
    blueText: Color(0xFF3D5C74),
    purpleText: Color(0xFF5B4B6B),
    headerChip: Color(0xFF7C2A3B),
    headerDivider: Color(0xFF8A3547),
    headerSegment: Color(0xFF6E1D2F),
    headerButton: Color(0x33FFFFFF),
    illustrationLine: Color(0xFF7C2A3B),
    danger: Color(0xFFB3261E),
    dangerTint: Color(0xFFFCE9E7),
  );

  static const AppPalette graphite = AppPalette(
    id: AppThemeId.graphite,
    label: 'أسود ورمادي',
    primary: Color(0xFF0F0F12),
    secondary: Color(0xFF4C4E5A),
    accent: Color(0xFFC9CBD1),
    mint: Color(0xFF20202A),
    gold: Color(0xFFC9CBD1),
    surface: Color(0xFF1C1C21),
    background: Color(0xFF14141A),
    border: Color(0xFF3A3A42),
    divider: Color(0xFF2A2A31),
    infoRow: Color(0xFF22222A),
    textPrimary: Color(0xFFF2F2F5),
    textSecondary: Color(0xFFA9A9B4),
    textMuted: Color(0xFF9A9AA6),
    textOnPrimary: Color(0xFFFFFFFF),
    textOnPrimaryMuted: Color(0xFFC9C9D2),
    neutralTint: Color(0xFF24242B),
    mintTint: Color(0xFF24242B),
    mintChip: Color(0xFF262630),
    sandTint: Color(0xFF2C2A26),
    sandChip: Color(0xFF2C2A26),
    blueTint: Color(0xFF222833),
    purpleTint: Color(0xFF262231),
    navPill: Color(0xFF2B2B33),
    progressTrack: Color(0xFF34343D),
    sandText: Color(0xFFD6C08A),
    blueText: Color(0xFF9DBBD6),
    purpleText: Color(0xFFC3B4D6),
    headerChip: Color(0xFF24242B),
    headerDivider: Color(0xFF34343D),
    headerSegment: Color(0xFF17171C),
    headerButton: Color(0x33FFFFFF),
    illustrationLine: Color(0xFF3A3A42),
    danger: Color(0xFFE06C75),
    dangerTint: Color(0xFF3A2226),
  );

  static const AppPalette sky = AppPalette(
    id: AppThemeId.sky,
    label: 'أزرق سماوي',
    primary: Color(0xFF17648F),
    secondary: Color(0xFF3C667F),
    accent: Color(0xFF3C667F),
    mint: Color(0xFFEAF6FF),
    gold: Color(0xFFF0B24A),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFF4FAFF),
    border: Color(0xFFCFE6F5),
    divider: Color(0xFFE3F0F9),
    infoRow: Color(0xFFEAF6FF),
    textPrimary: Color(0xFF0B3B5A),
    textSecondary: Color(0xFF4A7893),
    textMuted: Color(0xFF4A7893),
    textOnPrimary: Color(0xFFFFFFFF),
    textOnPrimaryMuted: Color(0xFFCFE8F7),
    neutralTint: Color(0xFFEEF4F8),
    mintTint: Color(0xFFEAF6FF),
    mintChip: Color(0xFFEAF6FF),
    sandTint: Color(0xFFFDF2DE),
    sandChip: Color(0xFFFDF2DE),
    blueTint: Color(0xFFE5F1F9),
    purpleTint: Color(0xFFEEEBF6),
    navPill: Color(0xFFDCEEFB),
    progressTrack: Color(0xFFCFE6F5),
    sandText: Color(0xFF8A6A1F),
    blueText: Color(0xFF3D5C74),
    purpleText: Color(0xFF5B4B6B),
    headerChip: Color(0xFF1F729E),
    headerDivider: Color(0xFF2A7FA8),
    headerSegment: Color(0xFF14587E),
    headerButton: Color(0x33FFFFFF),
    illustrationLine: Color(0xFF2A7FA8),
    danger: Color(0xFFB3261E),
    dangerTint: Color(0xFFFCE9E7),
  );

  /// Deep sky blue — the app's default look (user decision, 2026-12-18).
  /// Same token structure as every other palette, only the values are dark.
  static const AppPalette skyDark = AppPalette(
    id: AppThemeId.skyDark,
    label: 'سماوي غامق',
    primary: Color(0xFF1C5B85),
    secondary: Color(0xFF2E7CA8),
    accent: Color(0xFF8CC4E4),
    mint: Color(0xFF16303F),
    gold: Color(0xFFF0B24A),
    surface: Color(0xFF11242F),
    background: Color(0xFF0A1922),
    border: Color(0xFF2A4354),
    divider: Color(0xFF1B2E3A),
    infoRow: Color(0xFF142834),
    textPrimary: Color(0xFFEAF4FA),
    textSecondary: Color(0xFFA9C2D2),
    textMuted: Color(0xFF95B0C0),
    textOnPrimary: Color(0xFFFFFFFF),
    textOnPrimaryMuted: Color(0xFFCFE6F5),
    neutralTint: Color(0xFF172B37),
    mintTint: Color(0xFF16303F),
    mintChip: Color(0xFF1A3546),
    sandTint: Color(0xFF2C2A26),
    sandChip: Color(0xFF2C2A26),
    blueTint: Color(0xFF16293A),
    purpleTint: Color(0xFF1D2440),
    navPill: Color(0xFF1A3242),
    progressTrack: Color(0xFF26404F),
    sandText: Color(0xFFD6C08A),
    blueText: Color(0xFF9DBBD6),
    purpleText: Color(0xFFC3B4D6),
    headerChip: Color(0xFF1F5E86),
    headerDivider: Color(0xFF2A6E99),
    headerSegment: Color(0xFF17496B),
    headerButton: Color(0x33FFFFFF),
    illustrationLine: Color(0xFF2A6E99),
    danger: Color(0xFFE06C75),
    dangerTint: Color(0xFF3A2226),
  );

  /// The original Sakna green the app shipped with before the theme layer.
  static const AppPalette green = AppPalette(
    id: AppThemeId.green,
    label: 'أخضر',
    primary: Color(0xFF0B3122),
    secondary: Color(0xFF105A4B),
    accent: Color(0xFF105A4B),
    mint: Color(0xFFEFFFFC),
    gold: Color(0xFFF1CC79),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFF2F3F5),
    border: Color(0xFFDCE4DF),
    divider: Color(0xFFEFF1F0),
    infoRow: Color(0xFFEDF7F3),
    textPrimary: Color(0xFF0B3122),
    textSecondary: Color(0xFF64746E),
    textMuted: Color(0xFF64746E),
    textOnPrimary: Color(0xFFFFFFFF),
    textOnPrimaryMuted: Color(0xFFD3E2DC),
    neutralTint: Color(0xFFEEF0F1),
    mintTint: Color(0xFFE7F3EE),
    mintChip: Color(0xFFE7F2EC),
    sandTint: Color(0xFFFFF3DB),
    sandChip: Color(0xFFFFF4D9),
    blueTint: Color(0xFFE5EDF3),
    purpleTint: Color(0xFFEEE8F1),
    navPill: Color(0xFFE2F2EB),
    progressTrack: Color(0xFFD7E8DF),
    sandText: Color(0xFF8A6A1F),
    blueText: Color(0xFF3D5C74),
    purpleText: Color(0xFF5B4B6B),
    headerChip: Color(0xFF25473A),
    headerDivider: Color(0xFF2A4B3E),
    headerSegment: Color(0xFF234638),
    headerButton: Color(0x1FFFFFFF),
    illustrationLine: Color(0xFF265443),
    danger: Color(0xFFB3261E),
    dangerTint: Color(0xFFFCE9E7),
  );

  static const List<AppPalette> all = <AppPalette>[
    skyDark,
    burgundy,
    graphite,
    sky,
    green,
  ];

  static AppPalette byId(AppThemeId id) =>
      all.firstWhere((AppPalette palette) => palette.id == id);

  /// The palette in force right now. Set by the theme controller and used by
  /// pure style helpers that have no [BuildContext].
  static AppPalette current = skyDark;

  /// The palette in force for [context].
  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? burgundy;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      t < 0.5 ? this : (other as AppPalette? ?? this);
}
