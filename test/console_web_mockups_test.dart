import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/features/console_web/presentation/console_web_mockups.dart';

import 'support/load_fonts.dart';

/// Exports the web console mockups at 1440x900.
///
/// Run with: flutter test --update-goldens test/console_web_mockups_test.dart
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpMockup(WidgetTester tester, Widget mockup) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(AppPalette.burgundy),
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(1440, 900),
            devicePixelRatio: 1,
            textScaler: TextScaler.noScaling,
          ),
          child: mockup,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('web 01 overview', (WidgetTester tester) async {
    await pumpMockup(tester, const ConsoleOverviewMockup());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens_web/01-console-overview.png'),
    );
  });

  testWidgets('web 02 companies', (WidgetTester tester) async {
    await pumpMockup(tester, const ConsoleCompaniesMockup());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens_web/02-console-companies.png'),
    );
  });

  testWidgets('web 03 plans', (WidgetTester tester) async {
    await pumpMockup(tester, const ConsolePlansMockup());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens_web/03-console-plans.png'),
    );
  });
}
