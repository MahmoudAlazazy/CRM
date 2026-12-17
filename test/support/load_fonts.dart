import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Registers the Cairo faces and the Material icon font with the test engine so
/// screenshots use the real app typography instead of the placeholder font.
Future<void> loadAppFonts() async {
  const List<String> weights = <String>[
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
  ];

  final FontLoader cairo = FontLoader('Cairo');
  for (final String weight in weights) {
    final Uint8List bytes = await File('assets/fonts/Cairo-$weight.ttf')
        .readAsBytes();
    cairo.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  }
  await cairo.load();

  final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final File icons = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (!icons.existsSync()) {
    throw StateError('MaterialIcons font not found under $flutterRoot');
  }
  final Uint8List iconBytes = await icons.readAsBytes();
  final FontLoader materialIcons = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(ByteData.view(iconBytes.buffer)));
  await materialIcons.load();
}
