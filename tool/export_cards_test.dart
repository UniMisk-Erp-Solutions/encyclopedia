// Writes the website's bird card (the page behind "Download PDF") of every
// bird as an HTML file, for tool/make_new_pdfs.py. Run by that script.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:byteosaurus/bird_card_html.dart';
import 'package:byteosaurus/bird_widgets.dart';
import 'package:byteosaurus/birds_data.dart';
import 'package:byteosaurus/theme.dart';

void main() {
  test('export the bird cards', () {
    Kiosk.useGoogleFonts = false;
    final out = Directory(Platform.environment['CARDS_OUT']!)
      ..createSync(recursive: true);
    for (final bird in birds) {
      File('${out.path}/${bird.number}.html').writeAsStringSync(
        birdCardHtml(
          bird,
          assetBase: Platform.environment['CARDS_ASSETS']!,
          comesFromEn: comesFromText(bird, false),
          comesFromGu: comesFromText(bird, true),
        ),
      );
    }
    expect(birds, hasLength(60));
  });
}
