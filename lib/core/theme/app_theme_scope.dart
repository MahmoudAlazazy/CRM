import 'package:material_ui/material_ui.dart';

import 'app_theme_controller.dart';

/// Makes the theme controller reachable from any widget.
class AppThemeScope extends InheritedNotifier<AppThemeController> {
  const AppThemeScope({
    required AppThemeController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static AppThemeController of(BuildContext context) {
    final AppThemeScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppThemeScope is missing above this widget');
    return scope!.notifier!;
  }
}
