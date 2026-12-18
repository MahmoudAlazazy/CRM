import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/theme/app_theme_scope.dart';
import 'features/auth/presentation/login_screen.dart';

/// Sakna CRM: Arabic, RTL, Material 3.
class SaknaApp extends StatelessWidget {
  const SaknaApp({this.initialScreen, super.key});

  /// Where a cold start lands: the stored session's home, or the login screen.
  final Widget? initialScreen;

  @override
  Widget build(BuildContext context) {
    final AppThemeController theme = AppThemeScope.of(context);

    return AnimatedBuilder(
      animation: theme,
      builder: (BuildContext context, Widget? _) {
        AppColors.apply(theme.palette);
        return MaterialApp(
          title: 'Sakna CRM',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(theme.palette),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: initialScreen ?? const LoginScreen(),
        );
      },
    );
  }
}
