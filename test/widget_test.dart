import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nal_sarovar_kiosk/bird_widgets.dart';
import 'package:nal_sarovar_kiosk/birds.dart';
import 'package:nal_sarovar_kiosk/main.dart';

void main() {
  group('BirdFilter', () {
    test('no filter shows every bird, sorted A–Z or Z–A', () {
      final az = visibleBirds(const BirdFilter(), ascending: true);
      expect(az.length, birds.length);
      expect(az.first.name.en, 'Black-winged Stilt');
      final za = visibleBirds(const BirdFilter(), ascending: false);
      expect(za.first.name.en, 'Sarus Crane');
    });

    test('values in one group are OR, groups are AND', () {
      final residents = visibleBirds(
        const BirdFilter(statuses: {Status.resident}),
        ascending: true,
      );
      expect(residents.every((b) => b.status == Status.resident), isTrue);

      final marshResidents = visibleBirds(
        const BirdFilter(
          statuses: {Status.resident},
          habitats: {Habitat.marsh},
        ),
        ascending: true,
      ).map((b) => b.name.en);
      expect(marshResidents, ['Painted Stork', 'Sarus Crane']);

      final europeOrIndia = visibleBirds(
        const BirdFilter(origins: {Origin.europe, Origin.india}),
        ascending: true,
      );
      expect(europeOrIndia.length, greaterThan(residents.length));
    });

    test('residents count as seen in winter', () {
      final winter = visibleBirds(
        const BirdFilter(seasons: {Season.winter}),
        ascending: true,
      );
      expect(winter.length, birds.length);
      final allYear = visibleBirds(
        const BirdFilter(seasons: {Season.allYear}),
        ascending: true,
      );
      expect(allYear.every((b) => b.status == Status.resident), isTrue);
    });
  });

  testWidgets('home, sort, filter, bird page, language and tabs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The map's reeds animate forever, so use pump() and not pumpAndSettle().
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.pumpWidget(const KioskApp());
    expect(find.text('Explore the Birds'), findsOneWidget);
    expect(find.text('8 birds'), findsOneWidget);

    // Sort.
    await tester.tap(find.byKey(const Key('sort')));
    await settle();
    expect(find.text('Sort: Z–A'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sort')));
    await settle();

    // Filter to resident birds.
    await tester.tap(find.byKey(const Key('filter')));
    await settle();
    await tester.tap(
      find.descendant(
        of: find.byType(FilterSheet),
        matching: find.text('Resident'),
      ),
    );
    await settle();
    expect(find.text('Show 3 birds'), findsOneWidget);
    await tester.tap(find.byKey(const Key('apply-filter')));
    await settle();
    expect(find.text('3 birds'), findsOneWidget);
    expect(find.text('Filter · 1'), findsOneWidget);
    expect(find.text('Flamingo'), findsNothing);

    // Open a bird.
    await tester.ensureVisible(find.text('Painted Stork'));
    await tester.tap(find.text('Painted Stork'), warnIfMissed: false);
    await settle();
    expect(find.text('Mycteria leucocephala'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await settle();

    // Language.
    await tester.scrollUntilVisible(
      find.byKey(const Key('language')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('language')));
    await settle();
    expect(find.text('પક્ષીઓ જુઓ'), findsOneWidget);
    await tester.tap(find.byKey(const Key('language')));
    await settle();

    // Map tab and search.
    await tester.tap(find.text('Map'));
    await settle();
    expect(find.text('You are here'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await settle();
    await tester.tap(find.byKey(const Key('search')));
    await settle();
    await tester.enterText(find.byKey(const Key('search-field')), 'pel');
    await settle();
    expect(find.text('Great White Pelican'), findsOneWidget);
    expect(find.text('Sarus Crane'), findsNothing);
  });
}
