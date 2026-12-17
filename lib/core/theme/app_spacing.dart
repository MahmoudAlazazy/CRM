import 'package:flutter/painting.dart';

/// Spacing scale, radii and fixed component sizes.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal page gutter used by every screen.
  static const double page = 22;

  /// Inner padding of a card.
  static const double cardPadding = 14;

  static const double fieldHeight = 48;
  static const double buttonHeight = 48;
  static const double chipHeight = 43;
  static const double navBarHeight = 40;

  /// The one app-bar height every screen uses.
  static const double headerHeight = 72;
  static const double iconButtonSize = 46;
  static const double avatarSize = 36;
  static const double heroAvatarSize = 66;
  static const double progressBarHeight = 8;
}

abstract final class AppRadius {
  static const double card = 16;
  static const double field = 12;
  static const double button = 12;
  static const double chip = 10;
  static const double avatar = 10;
  static const double sheet = 24;
  static const double header = 24;
  static const double pill = 100;

  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius fieldBorder = BorderRadius.all(
    Radius.circular(field),
  );
  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius chipBorder = BorderRadius.all(
    Radius.circular(chip),
  );
  static const BorderRadius avatarBorder = BorderRadius.all(
    Radius.circular(avatar),
  );
  static const BorderRadius headerBottom = BorderRadius.vertical(
    bottom: Radius.circular(header),
  );
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Elevation used by white cards: a soft, low-contrast shadow.
abstract final class AppShadows {
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x0D0B3122), blurRadius: 16, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> none = <BoxShadow>[];
}
