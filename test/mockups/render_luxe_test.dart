import 'dart:io';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

import '../support/load_fonts.dart';
import 'luxe_directions_mockup.dart';

Future<void> _loadFamily(String family, List<String> paths) async {
  final FontLoader loader = FontLoader(family);
  for (final String p in paths) {
    final Uint8List bytes = await File(p).readAsBytes();
    loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<ui.Image> _loadImage(WidgetTester tester, String path) async {
  late ui.Image image;
  await tester.runAsync(() async {
    final Uint8List bytes = await File(path).readAsBytes();
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frame = await codec.getNextFrame();
    image = frame.image;
  });
  return image;
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await _loadFamily('Amiri', <String>['test/mockups/assets/Amiri-Regular.ttf']);
    await _loadFamily('AmiriBold', <String>['test/mockups/assets/Amiri-Bold.ttf']);
    await _loadFamily('ReemKufi', <String>['test/mockups/assets/ReemKufi.ttf']);
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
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

  testWidgets('A cinematic splash', (WidgetTester tester) async {
    await pump(tester, const LuxeSplash(direction: LuxeDirection.cinematic));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/luxe/a-splash.png'),
    );
  });

  testWidgets('A cinematic onboarding', (WidgetTester tester) async {
    await pump(tester, const LuxeOnboarding(direction: LuxeDirection.cinematic));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/luxe/a-onboarding.png'),
    );
  });

  testWidgets('B photo splash', (WidgetTester tester) async {
    final ui.Image photo =
        await _loadImage(tester, 'test/mockups/assets/villa-dusk.jpg');
    await pump(tester, LuxeSplash(direction: LuxeDirection.photographic, photo: photo));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/luxe/b-splash.png'),
    );
  });

  testWidgets('B photo onboarding', (WidgetTester tester) async {
    final ui.Image photo =
        await _loadImage(tester, 'test/mockups/assets/villa-pool.jpg');
    await pump(tester, LuxeOnboarding(direction: LuxeDirection.photographic, photo: photo));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/luxe/b-onboarding.png'),
    );
  });

  testWidgets('C 3D splash', (WidgetTester tester) async {
    await pump(tester, const LuxeSplash(direction: LuxeDirection.threed));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/luxe/c-splash.png'),
    );
  });

  testWidgets('C 3D onboarding', (WidgetTester tester) async {
    await pump(tester, const LuxeOnboarding(direction: LuxeDirection.threed));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/luxe/c-onboarding.png'),
    );
  });
}
