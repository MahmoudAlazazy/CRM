import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import '../support/screenshot_frame.dart';
import 'plans_mockup.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    double offset,
    bool yearly, {
    bool startAtPro = false,
    bool onlyPro = false,
  }) async {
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
          child: ScreenshotFrame(
            child: PlansMockup(
              scrollOffset: offset,
              yearly: yearly,
              startAtPro: startAtPro,
              onlyPro: onlyPro,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('plans 1 top', (WidgetTester tester) async {
    await pump(tester, 0, false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01-plans-top.png'),
    );
  });

  testWidgets('plans 2 cards', (WidgetTester tester) async {
    await pump(tester, 300, false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02-plans-cards.png'),
    );
  });

  testWidgets('plans 3 bottom yearly', (WidgetTester tester) async {
    await pump(tester, 620, true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-plans-yearly.png'),
    );
  });

  testWidgets('plans 4 professional card', (WidgetTester tester) async {
    await pump(tester, 240, false, onlyPro: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04-plans-pro.png'),
    );
  });
}
