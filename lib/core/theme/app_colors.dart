import 'package:flutter/painting.dart';

/// The only place colors are defined for Sakna CRM.
///
/// Palette source: the approved mobile designs (dark green #0B3122,
/// teal #105A4B, mint #EFFFFC, white, page background #F2F3F5, gold accent).
abstract final class AppColors {
  // Brand.
  static const Color primary = Color(0xFF0B3122);
  static const Color secondary = Color(0xFF105A4B);
  static const Color mint = Color(0xFFEFFFFC);
  static const Color gold = Color(0xFFF1CC79);

  // Surfaces.
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF2F3F5);
  static const Color border = Color(0xFFDCE4DF);
  static const Color divider = Color(0xFFEFF1F0);
  static const Color infoRow = Color(0xFFEDF7F3);

  // Text.
  static const Color textPrimary = Color(0xFF0B3122);
  static const Color textSecondary = Color(0xFF64746E);
  static const Color textMuted = Color(0xFF8A9A94);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnPrimaryMuted = Color(0xFFD3E2DC);

  // Tints used by stat tiles, avatars, chips and the goal card.
  /// Late / overdue state (guide: المتأخر بيظهر بالأحمر).
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerTint = Color(0xFFFCE9E7);

  static const Color neutralTint = Color(0xFFEEF0F1);
  static const Color mintTint = Color(0xFFE7F3EE);
  static const Color mintChip = Color(0xFFE7F2EC);
  static const Color sandTint = Color(0xFFFFF3DB);
  static const Color sandChip = Color(0xFFFFF4D9);
  static const Color blueTint = Color(0xFFE5EDF3);
  static const Color purpleTint = Color(0xFFEEE8F1);
  static const Color navPill = Color(0xFFE2F2EB);
  static const Color progressTrack = Color(0xFFD7E8DF);

  // Text that sits on the tints above.
  static const Color sandText = Color(0xFF8A6A1F);
  static const Color blueText = Color(0xFF3D5C74);
  static const Color purpleText = Color(0xFF5B4B6B);

  // Header extras.
  static const Color headerChip = Color(0xFF25473A);
  static const Color headerDivider = Color(0xFF2A4B3E);
  static const Color headerSegment = Color(0xFF234638);
  static const Color headerButton = Color(0x1FFFFFFF);

  // Decorative building illustration inside the green headers.
  static const Color illustrationLine = Color(0xFF265443);
}
