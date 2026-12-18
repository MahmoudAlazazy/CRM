import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import 'theme_splash_mockup.dart';

Future<void> _loadFamily(String family, List<String> paths) async {
  final FontLoader loader = FontLoader(family);
  for (final String p in paths) {
    final Uint8List bytes = await File(p).readAsBytes();
    loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await _loadFamily('Amiri', <String>['test/mockups/assets/Amiri-Regular.ttf']);
    await _loadFamily('AmiriBold', <String>['test/mockups/assets/Amiri-Bold.ttf']);
    await _loadFamily('ReemKufi', <String>['test/mockups/assets/ReemKufi.ttf']);
  });

  Future<void> pump(WidgetTester tester, AppPalette palette, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(palette),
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

  const Map<String, AppPalette> themes = <String, AppPalette>{
    'graphite': AppPalette.graphite,
    'sky': AppPalette.sky,
    'sky-dark': AppPalette.skyDark,
    'burgundy': AppPalette.burgundy,
    'green': AppPalette.green,
  };

  for (final MapEntry<String, AppPalette> entry in themes.entries) {
    testWidgets('splash on ${entry.key}', (WidgetTester tester) async {
      await pump(tester, entry.value, ThemeSplash(skin: ThemeSkin(entry.value)));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/theme/splash-${entry.key}.png'),
      );
    });
  }

  for (final String key in <String>['graphite', 'sky', 'sky-dark']) {
    testWidgets('onboarding on $key', (WidgetTester tester) async {
      final AppPalette palette = themes[key]!;
      await pump(tester, palette, ThemeOnboarding(skin: ThemeSkin(palette)));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/theme/onboarding-$key.png'),
      );
    });
  }
}
