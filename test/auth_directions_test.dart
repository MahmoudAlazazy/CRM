import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import 'mockups/auth_directions_mockup.dart';
import 'support/load_fonts.dart';

/// Renders the three auth directions as pictures only.
///   flutter test test/auth_directions_test.dart --update-goldens
void main() {
  setUpAll(() async {
    await loadAppFonts();
    applySky();
  });

  Future<void> shot(WidgetTester tester, Widget screen, String name) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(AppPalette.sky),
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
            padding: EdgeInsets.only(top: 44, bottom: 34),
            devicePixelRatio: 1,
            textScaler: TextScaler.noScaling,
          ),
          child: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('mockups/goldens/auth/$name.png'),
    );
  }

  testWidgets('A login', (WidgetTester tester) async {
    await shot(tester, directionALogin(), 'a-login');
  });
  testWidgets('A code', (WidgetTester tester) async {
    await shot(tester, directionACode(), 'a-code');
  });
  testWidgets('B login', (WidgetTester tester) async {
    await shot(tester, directionBLogin(), 'b-login');
  });
  testWidgets('B code', (WidgetTester tester) async {
    await shot(tester, directionBCode(), 'b-code');
  });
  testWidgets('C login', (WidgetTester tester) async {
    await shot(tester, directionCLogin(), 'c-login');
  });
  testWidgets('C code', (WidgetTester tester) async {
    await shot(tester, directionCCode(), 'c-code');
  });
}
