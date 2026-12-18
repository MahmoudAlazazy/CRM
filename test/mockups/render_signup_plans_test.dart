import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import '../support/screenshot_frame.dart';
import 'signup_plans_mockup.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, double offset, bool yearly) async {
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
            child: SignupPlansMockup(scrollOffset: offset, yearly: yearly),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('signup 1 top', (WidgetTester tester) async {
    await pump(tester, 0, false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01-signup-plans-top.png'),
    );
  });

  testWidgets('signup 2 plans', (WidgetTester tester) async {
    await pump(tester, 330, false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02-signup-plans-choices.png'),
    );
  });

  testWidgets('signup 3 bottom yearly', (WidgetTester tester) async {
    await pump(tester, 620, true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-signup-plans-bottom.png'),
    );
  });
}
