import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:byteosaurus/bird_widgets.dart';
import 'package:byteosaurus/birds.dart';
import 'package:byteosaurus/birds_data.dart';
import 'package:byteosaurus/main.dart';
import 'package:byteosaurus/theme.dart';

void main() {
  // Use the bundled fonts, so text is measured as in the browser (the test
  // default font has very wide letters and makes rows overflow).
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Kiosk.useGoogleFonts = false;
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load('assets/fonts/$f'));
      }
      await loader.load();
    }

    await load('Lora', ['Lora.ttf']);
    await load('Playfair Display', ['PlayfairDisplay.ttf']);
    await load('Inter', ['Inter.ttf']);
    await load('Noto Sans Gujarati', ['NotoSansGujarati.ttf']);
  });

  testWidgets('every bird name fits its card without being cut or split', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    // The room for the name on a phone card (2 columns on the 820 canvas).
    const width = 195.0;
    TextStyle style(double size) => Kiosk.serif(size, weight: FontWeight.w600);
    final bad = <String>[];
    for (final bird in birds) {
      for (final name in [bird.name.of(false), bird.name.of(true)]) {
        final size = fitFontSize(
          context,
          text: name,
          maxWidth: width,
          maxLines: 2,
          biggest: 44,
          smallest: 24,
          style: style,
        );
        final full = DefaultTextStyle.of(context).style.merge(style(size));
        TextPainter lay(String t, double w) => TextPainter(
          text: TextSpan(text: t, style: full),
          maxLines: 2,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: w);
        final cut = lay(name, width).didExceedMaxLines;
        final split = name
            .split(RegExp(r'\s+|(?<=-)'))
            .any((w) => lay(w, double.infinity).width > width);
        if (cut || split) bad.add(name);
      }
    }
    expect(bad, isEmpty);
  });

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

  testWidgets('home, search, sort, filter, bird sheet, and tour', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(540, 960);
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
    // Step the slide-up animation frame by frame until it has finished.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final resident = find.descendant(
      of: find.byType(FilterSheet),
      matching: find.text('Resident'),
    );
    await tester.ensureVisible(resident);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(resident);
    await settle();
    expect(find.text('Show 9 birds'), findsOneWidget);
    // Apply sits below the fold of the sheet; scroll it into view.
    await tester.ensureVisible(find.byKey(const Key('apply-filter')));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('apply-filter')));
    await tester.pump(const Duration(seconds: 2));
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
    await tester.ensureVisible(find.byType(BirdCard).first);
    // ensureVisible leaves the card under the pinned Explore bar; scroll it
    // into the middle of the screen before tapping.
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 400),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(BirdCard).first, warnIfMissed: false);
    // Step the slide-up animation frame by frame until it has finished.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BirdSheet), findsOneWidget);
    // The sheet is longer on a phone; scroll down to reach Fun Facts.
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(BirdSheet), const Offset(0, -1500));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Fun Facts'), findsOneWidget);

    expect(find.text('Explore on Map'), findsNothing);

    // Back closes the sheet and leaves the list as it was.
    await tester.ensureVisible(find.byKey(const Key('back')));
    await tester.tap(find.byKey(const Key('back')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BirdSheet), findsNothing);
    expect(find.byType(BirdCard), findsNWidgets(9));

    // Scroll back to the top so the header buttons are reachable.
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 3000),
    );
    await tester.pump(const Duration(seconds: 1));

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

    // Staff settings: touch the Forest Department logo, wrong then right
    // password, then 3 columns and the light / dark theme.
    Future<void> waitFrames() async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // The tour may still be scrolling the page, and the header fades out when
    // scrolled: let it finish, go back to the top, then touch the logo.
    await waitFrames();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 3000),
    );
    await waitFrames();
    // Call the logo's tap handler directly (the test window's hit test lands
    // on the scroll area there); the browser check covers the real touch.
    final hold = tester.widget<Listener>(find.byKey(const Key('staff-hold')));
    // A short press does nothing.
    hold.onPointerDown!(const PointerDownEvent());
    await tester.pump(const Duration(milliseconds: 500));
    hold.onPointerUp!(const PointerUpEvent());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Staff settings'), findsNothing);
    // Holding for about a second and a half asks for the password.
    hold.onPointerDown!(const PointerDownEvent());
    await tester.pump(const Duration(milliseconds: 1600));
    await waitFrames();
    expect(find.text('Staff settings'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('staff-password')), '00000');
    await tester.tap(find.byKey(const Key('staff-unlock')));
    await waitFrames();
    expect(find.text('Wrong password. Please try again.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('staff-password')), '578319');
    await tester.tap(find.byKey(const Key('staff-unlock')));
    await waitFrames();
    await tester.ensureVisible(find.byKey(const Key('layout-3')));
    await tester.tap(find.byKey(const Key('layout-3')));
    await waitFrames();
    await tester.ensureVisible(find.byKey(const Key('theme-light')));
    await tester.tap(find.byKey(const Key('theme-light')));
    await waitFrames();
    expect(Kiosk.light, isTrue);
    await tester.tap(find.byKey(const Key('theme-dark')));
    await waitFrames();
    expect(Kiosk.light, isFalse);
    await tester.ensureVisible(find.byKey(const Key('staff-done')));
    await tester.tap(find.byKey(const Key('staff-done')));
    await waitFrames();
    expect(find.byKey(const Key('staff-password')), findsNothing);

    // Language.
    await tester.tap(find.byKey(const Key('language')));
    await settle();
    expect(find.text('પક્ષીઓ જુઓ'), findsOneWidget);
  });

  testWidgets('the Home button clears the search', (tester) async {
    tester.view.physicalSize = const Size(540, 960);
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
