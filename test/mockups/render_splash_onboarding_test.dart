import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import 'splash_onboarding_mockup.dart';

Future<void> _pump(WidgetTester tester, Widget screen) async {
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
          padding: EdgeInsets.only(top: 44, bottom: 20),
          devicePixelRatio: 1,
          textScaler: TextScaler.noScaling,
        ),
        child: screen,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('splash', (WidgetTester tester) async {
    await _pump(tester, const SplashMockup());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash.png'),
    );
  });

  for (int i = 0; i < 3; i++) {
    testWidgets('onboarding ${i + 1}', (WidgetTester tester) async {
      await _pump(tester, OnboardingMockup(index: i));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/onboarding-${i + 1}.png'),
      );
    });
  }
}
