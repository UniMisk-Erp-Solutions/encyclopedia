import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nal_sarovar_kiosk/bird_widgets.dart';
import 'package:nal_sarovar_kiosk/birds.dart';
import 'package:nal_sarovar_kiosk/birds_data.dart';
import 'package:nal_sarovar_kiosk/main.dart';
import 'package:nal_sarovar_kiosk/theme.dart';

void main() {
  // Never download Google Fonts in tests.
  setUpAll(() => Kiosk.useGoogleFonts = false);

  group('BirdFilter', () {
    test('no filter shows every bird, sorted A–Z or Z–A', () {
      final az = visibleBirds(const BirdFilter(), ascending: true);
      expect(az.length, birds.length);
      expect(az.first.name.en, 'Baillon\'s Crake');
      final za = visibleBirds(const BirdFilter(), ascending: false);
      expect(za.first.name.en, 'Wood Sandpiper');
    });

    test('a shuffle seed gives a random but repeatable order', () {
      final a = visibleBirds(
        const BirdFilter(),
        ascending: true,
        shuffleSeed: 7,
      );
      final b = visibleBirds(
        const BirdFilter(),
        ascending: true,
        shuffleSeed: 7,
      );
      expect(a.map((x) => x.name.en), b.map((x) => x.name.en));
      expect(a.length, birds.length);
      expect(a.first.name.en, isNot('Baillon\'s Crake'));
    });

    test('values in one group are OR, groups are AND', () {
      final residents = visibleBirds(
        const BirdFilter(statuses: {Status.resident}),
        ascending: true,
      );
      expect(residents.every((b) => b.status == Status.resident), isTrue);

      final plantEaters = visibleBirds(
        const BirdFilter(diets: {Diet.herbivore}),
        ascending: true,
      );
      expect(plantEaters.every((b) => b.diet == Diet.herbivore), isTrue);
      expect(plantEaters, isNotEmpty);

      final europeOrIndia = visibleBirds(
        const BirdFilter(origins: {Origin.europe, Origin.india}),
        ascending: true,
      );
      expect(europeOrIndia.length, greaterThan(residents.length));
    });

    test('season filter matches the arrival season', () {
      final winter = visibleBirds(
        const BirdFilter(seasons: {Season.winter}),
        ascending: true,
      );
      expect(winter.every((b) => b.seasons.contains(Season.winter)), isTrue);
      final allYear = visibleBirds(
        const BirdFilter(seasons: {Season.allYear}),
        ascending: true,
      );
      expect(allYear.every((b) => b.status == Status.resident), isTrue);
    });
  });

  testWidgets(
    'home, search, sort, filter, bird sheet, tour and staff settings',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // The map's reeds animate forever, so use pump() and not pumpAndSettle().
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await tester.pumpWidget(const KioskApp(showLoading: false));
      expect(find.text('Explore the Birds'), findsOneWidget);
      // Only the first two rows are built at first (4 cards in 2 columns).
      expect(find.byType(BirdCard), findsNWidgets(4));
      // The rest are added a few seconds later.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(BirdCard), findsNWidgets(16));
      expect(find.text('60 birds'), findsNothing);
      expect(find.byKey(const Key('search-field')), findsOneWidget);

      // Sort.
      await tester.tap(find.byKey(const Key('sort')));
      await settle();
      expect(find.byKey(const Key('sort-za')), findsOneWidget);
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
      expect(find.text('Show 9 birds'), findsOneWidget);
      await tester.tap(find.byKey(const Key('apply-filter')));
      await settle();
      expect(find.byType(BirdCard), findsNWidgets(9));
      expect(find.byKey(const Key('filter-count')), findsOneWidget);
      expect(find.text('Great White Pelican'), findsNothing);

      // Search (filters still apply), then clear it.
      await tester.enterText(find.byKey(const Key('search-field')), 'grebe');
      await settle();
      expect(find.byType(BirdCard), findsNWidgets(1));
      await tester.tap(find.byKey(const Key('clear-search')));
      await settle();
      expect(find.byType(BirdCard), findsNWidgets(9));

      // Open a bird: a sheet slides up over the list.
      await tester.ensureVisible(find.text('Great Crested Grebe'));
      await tester.tap(find.text('Great Crested Grebe'), warnIfMissed: false);
      await settle();
      expect(find.byType(BirdSheet), findsOneWidget);
      expect(find.text('Fun Facts'), findsOneWidget);

      expect(find.text('Explore on Map'), findsNothing);

      // Back closes the sheet and leaves the list as it was.
      await tester.ensureVisible(find.byKey(const Key('back')));
      await tester.tap(find.byKey(const Key('back')));
      await settle();
      expect(find.byType(BirdSheet), findsNothing);
      expect(find.byType(BirdCard), findsNWidgets(9));

      // Help starts the guided tour: Next, then Skip.
      await tester.tap(find.byKey(const Key('help')));
      await settle();
      expect(find.text('Welcome to Nal Sarovar'), findsOneWidget);
      await tester.tap(find.byKey(const Key('guide-next')));
      await settle();
      expect(find.text('Step 2 of 10'), findsOneWidget);
      await tester.tap(find.byKey(const Key('guide-skip')));
      await settle();
      expect(find.text('Welcome to Nal Sarovar'), findsNothing);

      // Staff settings: hold the Forest Department logo 2 s, wrong then
      // right password, switch to 3 columns.
      final hold = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('staff-hold'))),
      );
      await tester.pump(const Duration(seconds: 2));
      await hold.up();
      await settle();
      expect(find.text('Staff settings'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('staff-password')), '00000');
      await tester.tap(find.byKey(const Key('staff-unlock')));
      await settle();
      expect(find.text('Wrong password. Please try again.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('staff-password')), '12345');
      await tester.tap(find.byKey(const Key('staff-unlock')));
      await settle();
      await tester.tap(find.byKey(const Key('layout-3')));
      await settle();
      expect(find.byKey(const Key('exit-app')), findsOneWidget);
      // The theme choice is in the settings; Light changes the colours.
      expect(find.byKey(const Key('theme-dark')), findsOneWidget);
      await tester.tap(find.byKey(const Key('theme-light')));
      await settle();
      expect(Kiosk.light, isTrue);
      await tester.tap(find.byKey(const Key('theme-dark')));
      await settle();
      expect(Kiosk.light, isFalse);
      await tester.tap(find.byKey(const Key('staff-done')));
      await settle();
      expect(find.byType(BirdCard), findsNWidgets(9));

      // Language.
      await tester.tap(find.byKey(const Key('language')));
      await settle();
      expect(find.text('પક્ષીઓ જુઓ'), findsOneWidget);
    },
  );

  testWidgets('returns to a clean home page after being idle', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.pumpWidget(
      const KioskApp(idleTimeout: Duration(minutes: 10), showLoading: false),
    );

    // A search and a bird sheet are open.
    await tester.enterText(find.byKey(const Key('search-field')), 'crane');
    await settle();
    await tester.tap(find.byType(BirdCard).first, warnIfMissed: false);
    await settle();
    expect(find.byType(BirdSheet), findsOneWidget);

    // Nine quiet minutes change nothing.
    await tester.pump(const Duration(minutes: 9));
    expect(find.byType(BirdSheet), findsOneWidget);

    // After ten, the sheet closes and the search is cleared.
    await tester.pump(const Duration(minutes: 2));
    await settle();
    expect(find.byType(BirdSheet), findsNothing);
    // Back to the first two rows; the rest follow after a moment.
    expect(find.byType(BirdCard), findsNWidgets(4));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(BirdCard), findsNWidgets(16));
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-field')),
    );
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('the Home button clears the search', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const KioskApp(showLoading: false));
    await tester.enterText(find.byKey(const Key('search-field')), 'crane');
    await tester.pump(const Duration(seconds: 1));
    // The Home button shows once the Explore bar is pinned at the top.
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -1400),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('more-menu')));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('menu-home')));
    await tester.pump(const Duration(seconds: 1));
    final field = tester.widget<TextField>(
      find.byKey(const Key('search-field')),
    );
    expect(field.controller!.text, isEmpty);
  });
}
