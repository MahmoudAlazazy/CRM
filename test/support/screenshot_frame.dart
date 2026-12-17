import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';

/// Draws the phone chrome (status bar + home indicator) around a screen so the
/// exported screenshots line up with the approved designs.
///
/// It is test-only: the app itself never renders these.
class ScreenshotFrame extends StatelessWidget {
  const ScreenshotFrame({
    required this.child,
    this.darkStatusBar = false,
    super.key,
  });

  final Widget child;

  /// True when the top of the screen is light, so the status bar turns dark.
  final bool darkStatusBar;

  @override
  Widget build(BuildContext context) {
    // The chrome follows the look: dark glyphs only when the header is light.
    final Color foreground =
        ThemeData.estimateBrightnessForColor(AppColors.primary) ==
            Brightness.dark
        ? Colors.white
        : const Color(0xFF0B3122);

    return Stack(
      children: <Widget>[
        Positioned.fill(child: child),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 47,
          child: IgnorePointer(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 20, 0),
                child: Row(
                  children: <Widget>[
                    Text(
                      '9:41',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.signal_cellular_alt_rounded,
                      size: 15,
                      color: foreground,
                    ),
                    const SizedBox(width: 5),
                    Icon(Icons.wifi_rounded, size: 15, color: foreground),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.battery_full_rounded,
                      size: 17,
                      color: foreground,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Container(
                height: 5,
                width: 134,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
