import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import 'navbar_mockup.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('navbar options', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1020);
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
        home: const MediaQuery(
          data: MediaQueryData(
            size: Size(390, 1020),
            padding: EdgeInsets.only(top: 40, bottom: 20),
            devicePixelRatio: 1,
            textScaler: TextScaler.noScaling,
          ),
          child: NavBarMockup(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/navbar-options.png'),
    );
  });
}
