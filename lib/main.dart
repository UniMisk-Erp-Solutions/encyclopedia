import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'bird_widgets.dart';
import 'birds.dart';
import 'kiosk_controller.dart';
import 'theme.dart';
import 'wetland_map.dart';

void main() {
  runApp(const KioskApp());
}

/// The kiosk is designed at 1080 x 1920 and scaled to fit any screen.
const _canvas = Size(1080, 1920);

class KioskApp extends StatelessWidget {
  const KioskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nal Sarovar Bird Sanctuary',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Kiosk.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B7A4A),
          brightness: Brightness.dark,
        ),
      ),
      // Draw on a fixed canvas and scale it, so the PC shows what the kiosk
      // shows. Sheets and dialogs also measure themselves against the canvas.
      builder: (context, child) => ColoredBox(
        color: Colors.black,
        child: Center(
          child: FittedBox(
            child: SizedBox.fromSize(
              size: _canvas,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: _canvas,
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                  viewInsets: EdgeInsets.zero,
                ),
                child: child!,
              ),
            ),
          ),
        ),
      ),
      home: const KioskShell(),
    );
  }
}

/// The four tabs and the bottom navigation bar.
class KioskShell extends StatefulWidget {
  const KioskShell({super.key});

  @override
  State<KioskShell> createState() => _KioskShellState();
}

class _KioskShellState extends State<KioskShell> {
  final _controller = KioskController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final c = _controller;
        return Scaffold(
          backgroundColor: Kiosk.background,
          body: Column(
            children: [
              Expanded(
                child: switch (c.tab) {
                  KioskTab.home => HomeTab(controller: c),
                  KioskTab.explore => ExploreTab(controller: c),
                  KioskTab.map => MapTab(controller: c),
                  KioskTab.more => MoreTab(controller: c),
                },
              ),
              _NavBar(controller: c),
            ],
          ),
        );
      },
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    Widget item(KioskTab tab, String label, Widget Function(Color, bool) icon) {
      final active = c.tab == tab;
      final color = active ? Kiosk.cream : Kiosk.sage.withValues(alpha: 0.75);
      return Expanded(
        child: InkWell(
          onTap: () => c.setTab(tab),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon(color, active),
              const SizedBox(height: 10),
              Text(
                label,
                style: Kiosk.body(
                  24,
                  color: color,
                  weight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Kiosk.navBar,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            item(
              KioskTab.home,
              c.t('Home', 'હોમ'),
              (color, active) => Icon(
                active ? Icons.home_rounded : Icons.home_outlined,
                size: 52,
                color: color,
              ),
            ),
            item(
              KioskTab.explore,
              c.t('Explore', 'શોધખોળ'),
              (color, active) =>
                  BinocularsIcon(size: 46, color: color, filled: active),
            ),
            item(
              KioskTab.map,
              c.t('Map', 'નકશો'),
              (color, active) => Icon(
                active ? Icons.location_on : Icons.location_on_outlined,
                size: 50,
                color: color,
              ),
            ),
            item(
              KioskTab.more,
              c.t('More', 'વધુ'),
              (color, active) => Icon(
                active ? Icons.grid_view_rounded : Icons.grid_view_outlined,
                size: 48,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round frosted button used in the header (language, search).
Widget _headerButton({
  Key? key,
  required Widget child,
  required VoidCallback onTap,
}) => Glass(
  key: key,
  onTap: onTap,
  tint: 0.16,
  child: SizedBox.square(dimension: 92, child: Center(child: child)),
);

/// Sunset hero with the bird sheet overlapping it.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.controller});

  final KioskController controller;

  static const _heroHeight = 900.0;
  static const _sheetTop = 790.0;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SingleChildScrollView(
      child: Stack(
        children: [
          SizedBox(
            height: _heroHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const RepaintBoundary(
                  child: CustomPaint(painter: SunsetPainter()),
                ),
                Positioned(
                  left: 60,
                  right: 60,
                  top: 64,
                  child: Row(
                    children: [
                      const LogoBird(size: 104),
                      const SizedBox(width: 22),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.t('Nal Sarovar', 'નળ સરોવર'),
                            style: Kiosk.heading(48),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c.t('Bird Sanctuary', 'પક્ષી અભયારણ્ય'),
                            style: Kiosk.body(
                              28,
                              color: Kiosk.cream.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Shows the language you will switch to.
                      _headerButton(
                        key: const Key('language'),
                        onTap: () => c.setGujarati(!c.gujarati),
                        child: Text(
                          c.gujarati ? 'EN' : 'ગુ',
                          style: Kiosk.body(34, weight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 20),
                      _headerButton(
                        key: const Key('search'),
                        onTap: () => openSearch(context, c),
                        child: const Icon(
                          Icons.search,
                          size: 46,
                          color: Kiosk.cream,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 60,
                  right: 60,
                  bottom: _heroHeight - _sheetTop + 64,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.t('Discover', 'નળ સરોવરને'),
                        style: Kiosk.heading(
                          88,
                          color: const Color(0xFFE2D9C6),
                        ),
                      ),
                      Text(
                        c.t('Nal Sarovar', 'જાણો'),
                        style: Kiosk.heading(88),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        c.t(
                          'Explore the vibrant birdlife\nof Gujarat',
                          'ગુજરાતના રંગબેરંગી\nપક્ષીજીવનને જાણો',
                        ),
                        style: Kiosk.body(36),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Container(width: 84, height: 4, color: Kiosk.cream),
                          Container(
                            width: 64,
                            height: 4,
                            color: Kiosk.cream.withValues(alpha: 0.35),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: _sheetTop),
            child: Container(
              constraints: BoxConstraints(
                minHeight: _canvas.height - 150 - _sheetTop,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Kiosk.sheetTop, Kiosk.sheet],
                  stops: [0, 0.3],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(44),
                ),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(58, 24, 58, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: sheetHandle()),
                  const SizedBox(height: 44),
                  BirdSection(controller: c),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// All birds without the hero.
class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(58, 72, 58, 56),
      child: BirdSection(controller: controller),
    );
  }
}

class MapTab extends StatelessWidget {
  const MapTab({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Padding(
      padding: const EdgeInsets.fromLTRB(58, 72, 58, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.t('Sanctuary map', 'અભયારણ્યનો નકશો'), style: Kiosk.heading(60)),
          const SizedBox(height: 12),
          Text(
            c.t(
              'An illustration, not to scale.',
              'આ ચિત્ર છે, માપ પ્રમાણે નથી.',
            ),
            style: Kiosk.body(30, color: Kiosk.sage),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: WetlandMap(youAreHere: c.t('You are here', 'તમે અહીં છો')),
          ),
        ],
      ),
    );
  }
}

class MoreTab extends StatelessWidget {
  const MoreTab({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    Widget language(String label, bool gujarati) => Expanded(
      child: GlassPill(
        label: label,
        fontSize: 34,
        height: 110,
        highlighted: c.gujarati == gujarati,
        onTap: () => c.setGujarati(gujarati),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(58, 72, 58, 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.t('More', 'વધુ'), style: Kiosk.heading(60)),
          const SizedBox(height: 56),
          Text(c.t('Language', 'ભાષા'), style: Kiosk.heading(40)),
          const SizedBox(height: 24),
          Row(
            children: [
              language('English', false),
              const SizedBox(width: 24),
              language('ગુજરાતી', true),
            ],
          ),
          const SizedBox(height: 64),
          Text(
            c.t('About Nal Sarovar', 'નળ સરોવર વિશે'),
            style: Kiosk.heading(40),
          ),
          const SizedBox(height: 24),
          // Draft text: have the sanctuary staff check it.
          Text(
            c.t(
              'Nal Sarovar is a large, shallow lake and marshland about 60 km '
                  'west of Ahmedabad. It has been a bird sanctuary since 1969 '
                  'and a Ramsar wetland of international importance since '
                  '2012. Every winter it fills with migratory birds from '
                  'Central Asia, Siberia and Europe.',
              'નળ સરોવર અમદાવાદથી લગભગ 60 કિમી પશ્ચિમે આવેલું મોટું, છીછરું '
                  'સરોવર અને કળણ વિસ્તાર છે. તે 1969થી પક્ષી અભયારણ્ય છે અને '
                  '2012થી આંતરરાષ્ટ્રીય મહત્ત્વની રામસર ભેજભૂમિ છે. દર શિયાળે '
                  'મધ્ય એશિયા, સાઇબિરીયા અને યુરોપથી સ્થળાંતરી પક્ષીઓ અહીં આવે છે.',
            ),
            style: Kiosk.body(34, color: Kiosk.sage).copyWith(height: 1.55),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search
// ---------------------------------------------------------------------------

void openSearch(BuildContext context, KioskController controller) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SearchScreen(controller: controller),
    ),
  );
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.controller});

  final KioskController controller;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final q = _query.trim().toLowerCase();
    final results = birds
        .where(
          (b) =>
              q.isEmpty ||
              b.name.en.toLowerCase().contains(q) ||
              b.name.gu.contains(q) ||
              b.scientific.toLowerCase().contains(q),
        )
        .toList();

    return Scaffold(
      backgroundColor: Kiosk.background,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(58, 64, 58, 0),
        child: Column(
          children: [
            Row(
              children: [
                _headerButton(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(
                    Icons.arrow_back,
                    size: 44,
                    color: Kiosk.cream,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Glass(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: TextField(
                      key: const Key('search-field'),
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      cursorColor: Kiosk.cream,
                      style: Kiosk.body(36),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: c.t('Search birds', 'પક્ષી શોધો'),
                        hintStyle: Kiosk.body(36, color: Kiosk.sage),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Expanded(
              child: results.isEmpty
                  ? Text(
                      c.t('No birds found.', 'કોઈ પક્ષી મળ્યું નથી.'),
                      style: Kiosk.body(34, color: Kiosk.sage),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 56),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 20),
                      itemBuilder: (_, i) => _result(results[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _result(Bird bird) {
    final c = widget.controller;
    return Glass(
      radius: 30,
      tint: 0.07,
      onTap: () => openBirdPage(context, bird, c),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox.square(
              dimension: 130,
              child: BirdPicture(look: bird.look, photo: bird.photo),
            ),
          ),
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bird.name.of(c.gujarati), style: Kiosk.heading(40)),
                const SizedBox(height: 6),
                Text(
                  bird.scientific,
                  style: Kiosk.body(
                    26,
                    color: Kiosk.sage,
                    style: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward, size: 44, color: Kiosk.cream),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
