import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/api/api_client.dart';
import 'features/settings/presentation/settings_billing_screen.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_theme_controller.dart';
import 'core/theme/app_theme_scope.dart';
import 'features/auth/presentation/login_screen.dart';

/// Sakna CRM: Arabic, RTL, Material 3.
class SaknaApp extends StatefulWidget {
  const SaknaApp({this.initialScreen, super.key});

  /// Where a cold start lands: the stored session's home, or the login screen.
  final Widget? initialScreen;

  @override
  State<SaknaApp> createState() => _SaknaAppState();
}

class _SaknaAppState extends State<SaknaApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // A write the server refused because the trial ended says so wherever the
    // person is, instead of failing silently.
    ApiClient.onTrialEnded = _showTrialEnded;
  }

  @override
  void dispose() {
    ApiClient.onTrialEnded = null;
    super.dispose();
  }

  void _showTrialEnded(ApiException error) {
    final BuildContext? context = _navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(error.message),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'اشترك دلوقتي',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => const SettingsBillingScreen(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeController theme = AppThemeScope.of(context);

    return AnimatedBuilder(
      animation: theme,
      builder: (BuildContext context, Widget? _) {
        AppColors.apply(theme.palette);
        return MaterialApp(
          navigatorKey: _navigatorKey,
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
          home: widget.initialScreen ?? const LoginScreen(),
        );
      },
    );
  }
}
