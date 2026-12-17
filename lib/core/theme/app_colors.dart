import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Colour tokens used by every widget.
///
/// The values come from the palette in force ([apply]), so switching the look
/// repaints the app without touching a single widget.
abstract final class AppColors {
  static AppPalette _current = AppPalette.burgundy;

  /// The palette currently in force.
  static AppPalette get palette => _current;

  /// Switches every colour token to [next].
  static void apply(AppPalette next) => _current = next;

  static Color get primary => _current.primary;

  static Color get secondary => _current.secondary;

  /// Accent for text and icons that sit on tinted surfaces.
  static Color get accent => _current.accent;

  static Color get mint => _current.mint;

  static Color get gold => _current.gold;

  static Color get surface => _current.surface;

  static Color get background => _current.background;

  static Color get border => _current.border;

  static Color get divider => _current.divider;

  static Color get infoRow => _current.infoRow;

  static Color get textPrimary => _current.textPrimary;

  static Color get textSecondary => _current.textSecondary;

  static Color get textMuted => _current.textMuted;

  static Color get textOnPrimary => _current.textOnPrimary;

  static Color get textOnPrimaryMuted => _current.textOnPrimaryMuted;

  static Color get neutralTint => _current.neutralTint;

  static Color get mintTint => _current.mintTint;

  static Color get mintChip => _current.mintChip;

  static Color get sandTint => _current.sandTint;

  static Color get sandChip => _current.sandChip;

  static Color get blueTint => _current.blueTint;

  static Color get purpleTint => _current.purpleTint;

  static Color get navPill => _current.navPill;

  static Color get progressTrack => _current.progressTrack;

  static Color get sandText => _current.sandText;

  static Color get blueText => _current.blueText;

  static Color get purpleText => _current.purpleText;

  static Color get headerChip => _current.headerChip;

  static Color get headerDivider => _current.headerDivider;

  static Color get headerSegment => _current.headerSegment;

  static Color get headerButton => _current.headerButton;

  static Color get illustrationLine => _current.illustrationLine;

  static Color get danger => _current.danger;

  static Color get dangerTint => _current.dangerTint;

}
