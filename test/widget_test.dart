import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:nal_sarovar_kiosk/main.dart';

void main() {
  testWidgets('language, category and bird page work', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The reeds animate forever, so use pump() rather than pumpAndSettle().
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.pumpWidget(const KioskApp());
    expect(find.text('You are here'), findsOneWidget);

    await tester.tap(find.text('ગુ'));
    await settle();
    expect(find.text('તમે અહીં છો'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await settle();
    await tester.tap(find.text('Ducks'));
    await settle();
    expect(find.text('Northern Pintail'), findsOneWidget);
    expect(find.text('Sarus Crane'), findsNothing);

    await tester.tap(find.text('Northern Pintail'));
    await settle();
    expect(find.text('Back to map'), findsOneWidget);
  });
}
