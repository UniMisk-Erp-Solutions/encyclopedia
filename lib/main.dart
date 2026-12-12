import 'package:material_ui/material_ui.dart';

import 'birds.dart';
import 'wetland_map.dart';

void main() {
  runApp(const KioskApp());
}

const _green = Color(0xFF2F6B4F);
const _paper = Color(0xFFF3F7EC);

class KioskApp extends StatelessWidget {
  const KioskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nal Sarovar Kiosk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _green)),
      // The whole app is designed at 1080 x 1920 and scaled to fit the screen,
      // so what you see on your PC matches the kiosk.
      builder: (context, child) => ColoredBox(
        color: Colors.black,
        child: Center(
          child: FittedBox(
            child: SizedBox(width: 1080, height: 1920, child: child),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _gujarati = false;
  Category _category = Category.all;

  String _t(String en, String gu) => _gujarati ? gu : en;

  @override
  Widget build(BuildContext context) {
    final shown = birds
        .where((b) => _category == Category.all || b.category == _category)
        .toList();

    return Scaffold(
      backgroundColor: _paper,
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 24),
            Expanded(
              child: WetlandMap(youAreHere: _t('You are here', 'તમે અહીં છો')),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 428,
              child: ListView.separated(
                key: ValueKey(_category),
                itemCount: shown.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, i) => _birdRow(shown[i]),
              ),
            ),
            const SizedBox(height: 24),
            _categories(),
            const SizedBox(height: 24),
            _searchBar(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        _roundButton(
          child: const Icon(Icons.home, size: 56, color: Colors.white),
          onTap: () => setState(() => _category = Category.all),
        ),
        Expanded(
          child: Text(
            _t('Nal Sarovar', 'નળ સરોવર'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: _green,
            ),
          ),
        ),
        // The button shows the language you will switch to.
        _roundButton(
          child: Text(
            _gujarati ? 'EN' : 'ગુ',
            style: const TextStyle(fontSize: 44, color: Colors.white),
          ),
          onTap: () => setState(() => _gujarati = !_gujarati),
        ),
      ],
    );
  }

  Widget _roundButton({required Widget child, required VoidCallback onTap}) {
    return Material(
      color: _green,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(width: 120, height: 120, child: Center(child: child)),
      ),
    );
  }

  Widget _card({
    required Widget child,
    VoidCallback? onTap,
    Color color = Colors.white,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );
  }

  /// Placeholder until real bird photos are added.
  Widget _thumbnail(double size) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFFD5E8C8),
      child: Icon(Icons.flutter_dash, size: size * 0.6, color: _green),
    );
  }

  Widget _birdRow(Bird bird) {
    return _card(
      onTap: () => _showBird(bird),
      child: SizedBox(
        height: 132,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              _thumbnail(100),
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bird.name.of(_gujarati),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      bird.category.label.of(_gujarati),
                      style: const TextStyle(fontSize: 28, color: _green),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 64, color: _green),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categories() {
    Widget tile(Category category) {
      final selected = category == _category;
      return Expanded(
        child: _card(
          color: selected ? _green : Colors.white,
          onTap: () => setState(() => _category = category),
          child: SizedBox(
            height: 120,
            child: Center(
              child: Text(
                category.label.of(_gujarati),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : _green,
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget row(List<Category> items) => Row(
      children: [
        for (final (i, category) in items.indexed) ...[
          if (i > 0) const SizedBox(width: 16),
          tile(category),
        ],
      ],
    );

    return Column(
      children: [
        row(Category.values.sublist(0, 3)),
        const SizedBox(height: 16),
        row(Category.values.sublist(3)),
      ],
    );
  }

  Widget _searchBar() {
    return _card(
      onTap: () => _showMessage(
        _t('Search is coming next.', 'શોધ સુવિધા ટૂંક સમયમાં.'),
      ),
      child: SizedBox(
        height: 120,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search, size: 56, color: _green),
            const SizedBox(width: 20),
            Text(
              _t('Search birds', 'પક્ષી શોધો'),
              style: const TextStyle(fontSize: 40, color: _green),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text, style: const TextStyle(fontSize: 32))),
      );
  }

  void _showBird(Bird bird) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          backgroundColor: _paper,
          body: Padding(
            padding: const EdgeInsets.all(56),
            child: Column(
              children: [
                const SizedBox(height: 80),
                _thumbnail(520),
                const SizedBox(height: 56),
                Text(
                  bird.name.of(_gujarati),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: _green,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  bird.about.of(_gujarati),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 44, height: 1.5),
                ),
                const SizedBox(height: 56),
                // Disabled until a recording is added.
                _bigButton(
                  Icons.volume_up,
                  _t('Bird call (coming soon)', 'પક્ષીનો અવાજ (ટૂંક સમયમાં)'),
                  null,
                ),
                const Spacer(),
                _bigButton(
                  Icons.arrow_back,
                  _t('Back to map', 'નકશા પર પાછા'),
                  () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bigButton(IconData icon, String label, VoidCallback? onPressed) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(130),
        textStyle: const TextStyle(fontSize: 40),
        iconSize: 56,
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
