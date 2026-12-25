import 'package:flutter_test/flutter_test.dart';

import 'package:byteosaurus/birds_data.dart';
import 'package:byteosaurus/pdf_link.dart';

void main() {
  test('every QR code opens the PDF of its own bird', () {
    expect(pdfFiles, hasLength(birds.length));
    for (final bird in birds) {
      final name = bird.name
          .of(false)
          .replaceAll("'", '')
          .replaceAll(RegExp('[^A-Za-z0-9]+'), ' ')
          .trim()
          .replaceAll(' ', '_');
      expect(pdfUrl(bird.number), '$pdfBaseUrl${bird.number}_$name.pdf');
    }
  });
}
