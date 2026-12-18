import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import '../support/screenshot_frame.dart';
import 'profile_hub_mockup.dart';

/// Renders the profile-hub mockup at four scroll positions.
///   flutter test test/mockups/render_profile_hub_test.dart --update-goldens
void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, double offset) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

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
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 47, bottom: 34),
            devicePixelRatio: 1,
            textScaler: TextScaler.noScaling,
          ),
          child: ScreenshotFrame(child: ProfileHubMockup(scrollOffset: offset)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('mockup 1 top', (WidgetTester tester) async {
    await pump(tester, 0);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01-profile-hub-top.png'),
    );
  });

  testWidgets('mockup 2 reports', (WidgetTester tester) async {
    await pump(tester, 430);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02-profile-hub-reports.png'),
    );
  });

  testWidgets('mockup 3 settings', (WidgetTester tester) async {
    await pump(tester, 900);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-profile-hub-settings.png'),
    );
  });

  testWidgets('mockup 4 bottom', (WidgetTester tester) async {
    await pump(tester, 1250);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04-profile-hub-bottom.png'),
    );
  });
}
