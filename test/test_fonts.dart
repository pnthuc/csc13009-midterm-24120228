import 'package:flutter/services.dart';

Future<void> loadTestFonts() async {
  final font = FontLoader('BeVietnamPro');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    font.addFont(rootBundle.load('assets/fonts/BeVietnamPro-$weight.ttf'));
  }
  await font.load();
  await (FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
      .load();
}
