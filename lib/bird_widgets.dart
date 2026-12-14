// The "Explore the Birds" section (heading, Sort, Filter, card grid), the bird
// card, the Filter sheet and the bird page.

import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'birds.dart';
import 'kiosk_controller.dart';
import 'theme.dart';

/// Heading, Sort and Filter buttons and the 2-column grid of bird cards.
class BirdSection extends StatelessWidget {
  const BirdSection({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final shown = c.shownBirds;
    final filters = c.filter.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                c.t('Explore the Birds', 'પક્ષીઓ જુઓ'),
                style: Kiosk.heading(52),
              ),
            ),
            Text(
              c.t('${shown.length} birds', '${shown.length} પક્ષી'),
              style: Kiosk.body(26, color: Kiosk.sage),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            GlassPill(
              key: const Key('sort'),
              icon: Icons.swap_vert,
              label: c.ascending
                  ? c.t('Sort: A–Z', 'ક્રમ: A–Z')
                  : c.t('Sort: Z–A', 'ક્રમ: Z–A'),
              onTap: c.toggleSort,
            ),
            const SizedBox(width: 18),
            GlassPill(
              key: const Key('filter'),
              icon: Icons.tune,
              label: filters == 0
                  ? c.t('Filter', 'ફિલ્ટર')
                  : c.t('Filter · $filters', 'ફિલ્ટર · $filters'),
              highlighted: filters > 0,
              onTap: () => openFilterSheet(context, c),
            ),
          ],
        ),
        const SizedBox(height: 36),
        if (shown.isEmpty)
          _NoMatches(controller: c)
        else
          for (var i = 0; i < shown.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: BirdCard(bird: shown[i], controller: c),
                ),
                const SizedBox(width: 30),
                Expanded(
                  child: i + 1 < shown.length
                      ? BirdCard(bird: shown[i + 1], controller: c)
                      : const SizedBox(),
                ),
              ],
            ),
          ],
      ],
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches({required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 120),
      child: Column(
        children: [
          Text(
            controller.t(
              'No birds match these filters.',
              'આ ફિલ્ટર સાથે કોઈ પક્ષી મળ્યું નથી.',
            ),
            textAlign: TextAlign.center,
            style: Kiosk.body(34, color: Kiosk.sage),
          ),
          const SizedBox(height: 32),
          GlassPill(
            icon: Icons.close,
            label: controller.t('Clear filters', 'ફિલ્ટર દૂર કરો'),
            onTap: () => controller.setFilter(const BirdFilter()),
          ),
        ],
      ),
    );
  }
}

class BirdCard extends StatelessWidget {
  const BirdCard({super.key, required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final favourite = c.isFavourite(bird);
    void open() => openBirdPage(context, bird, c);

    return AspectRatio(
      aspectRatio: 0.96,
      child: Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            fit: StackFit.expand,
            children: [
              BirdPicture(look: bird.look, photo: bird.photo),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0, 0.35, 1],
                  ),
                ),
              ),
              Positioned(
                left: 26,
                right: 112,
                bottom: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bird.name.of(c.gujarati),
                      maxLines: 2,
                      style: Kiosk.heading(
                        35,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bird.scientific,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Kiosk.body(
                        23,
                        color: Kiosk.sage,
                        style: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              // Tapping anywhere on the card opens the bird.
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: open),
                ),
              ),
              Positioned(
                left: 22,
                top: 22,
                child: GlassPill(
                  label: bird.status.label.of(c.gujarati),
                  fontSize: 22,
                  height: 48,
                ),
              ),
              Positioned(
                right: 22,
                top: 22,
                child: Glass(
                  tint: 0.1,
                  onTap: () => c.toggleFavourite(bird),
                  child: SizedBox.square(
                    dimension: 64,
                    child: Icon(
                      favourite ? Icons.favorite : Icons.favorite_border,
                      size: 38,
                      color: favourite ? const Color(0xFFF08A9A) : Kiosk.cream,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 24,
                bottom: 26,
                child: Material(
                  color: Kiosk.cream,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: open,
                    child: const SizedBox.square(
                      dimension: 72,
                      child: Icon(
                        Icons.arrow_forward,
                        size: 38,
                        color: Kiosk.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter sheet
// ---------------------------------------------------------------------------

Future<void> openFilterSheet(
  BuildContext context,
  KioskController controller,
) async {
  final result = await showModalBottomSheet<BirdFilter>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 1080),
    backgroundColor: Kiosk.sheet,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(44)),
    ),
    builder: (_) => FilterSheet(controller: controller),
  );
  if (result != null) controller.setFilter(result);
}

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.controller});

  final KioskController controller;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late BirdFilter _draft = widget.controller.filter;

  String _t(String en, String gu) => widget.controller.t(en, gu);

  Set<T> _toggle<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  @override
  Widget build(BuildContext context) {
    final gu = widget.controller.gujarati;
    final matches = visibleBirds(_draft, ascending: true).length;

    Widget group<T extends Enum>(
      String title,
      List<T> values,
      Label Function(T) label,
      Set<T> selected,
      BirdFilter Function(Set<T>) update,
    ) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Kiosk.heading(36)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final value in values)
                  _Choice(
                    label: label(value).of(gu),
                    selected: selected.contains(value),
                    onTap: () => setState(
                      () => _draft = update(_toggle(selected, value)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 24, 60, 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: sheetHandle()),
          const SizedBox(height: 36),
          Text(_t('Filter birds', 'પક્ષી ફિલ્ટર કરો'), style: Kiosk.heading(56)),
          const SizedBox(height: 40),
          group(
            _t('Country / Origin', 'દેશ / મૂળ'),
            Origin.values,
            (o) => o.label,
            _draft.origins,
            (s) => _draft.copyWith(origins: s),
          ),
          group(
            _t('Season / Time of year', 'ઋતુ / વર્ષનો સમય'),
            Season.values,
            (s) => s.label,
            _draft.seasons,
            (s) => _draft.copyWith(seasons: s),
          ),
          group(
            _t('Migration status', 'સ્થળાંતર'),
            Status.values,
            (s) => s.label,
            _draft.statuses,
            (s) => _draft.copyWith(statuses: s),
          ),
          group(
            _t('Habitat', 'રહેઠાણ'),
            Habitat.values,
            (h) => h.label,
            _draft.habitats,
            (s) => _draft.copyWith(habitats: s),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: _draft.count == 0
                    ? null
                    : () => setState(() => _draft = const BirdFilter()),
                style: TextButton.styleFrom(
                  foregroundColor: Kiosk.cream,
                  textStyle: Kiosk.body(30),
                  minimumSize: const Size(0, 96),
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                ),
                child: Text(_t('Clear all', 'બધું દૂર કરો')),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: FilledButton(
                  key: const Key('apply-filter'),
                  onPressed: () => Navigator.of(context).pop(_draft),
                  style: FilledButton.styleFrom(
                    backgroundColor: Kiosk.cream,
                    foregroundColor: Kiosk.ink,
                    minimumSize: const Size.fromHeight(96),
                    textStyle: Kiosk.body(32, weight: FontWeight.w600),
                  ),
                  child: Text(
                    _t('Show $matches birds', '$matches પક્ષી બતાવો'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Kiosk.ink : Kiosk.cream;
    return Material(
      color: selected ? Kiosk.cream : Colors.white.withValues(alpha: 0.06),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? Kiosk.cream
              : Colors.white.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: SizedBox(
            height: 72,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check, size: 32, color: color),
                  const SizedBox(width: 10),
                ],
                Text(label, style: Kiosk.body(28, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The drag-handle pill at the top of a sheet.
Widget sheetHandle() => Container(
  width: 96,
  height: 10,
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: 0.25),
    borderRadius: BorderRadius.circular(5),
  ),
);

// ---------------------------------------------------------------------------
// Bird page
// ---------------------------------------------------------------------------

void openBirdPage(BuildContext context, Bird bird, KioskController controller) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BirdPage(bird: bird, controller: controller),
    ),
  );
}

class BirdPage extends StatelessWidget {
  const BirdPage({super.key, required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final gu = c.gujarati;
        final favourite = c.isFavourite(bird);
        return Scaffold(
          backgroundColor: Kiosk.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 860,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    BirdPicture(look: bird.look, photo: bird.photo),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.3),
                            Colors.transparent,
                            Kiosk.background,
                          ],
                          stops: const [0, 0.3, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 60,
                      top: 56,
                      child: Glass(
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox.square(
                          dimension: 92,
                          child: Icon(
                            Icons.arrow_back,
                            size: 44,
                            color: Kiosk.cream,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 60,
                      top: 56,
                      child: Glass(
                        onTap: () => c.toggleFavourite(bird),
                        child: SizedBox.square(
                          dimension: 92,
                          child: Icon(
                            favourite ? Icons.favorite : Icons.favorite_border,
                            size: 46,
                            color: favourite
                                ? const Color(0xFFF08A9A)
                                : Kiosk.cream,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(60, 0, 60, 56),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bird.name.of(gu), style: Kiosk.heading(80)),
                      const SizedBox(height: 12),
                      Text(
                        bird.scientific,
                        style: Kiosk.body(
                          36,
                          color: Kiosk.sage,
                          style: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          _fact(
                            bird.status == Status.migratory
                                ? Icons.flight_takeoff
                                : Icons.home_outlined,
                            bird.status.label.of(gu),
                          ),
                          for (final s in bird.seasons)
                            _fact(Icons.calendar_month_outlined, s.label.of(gu)),
                          for (final o in bird.origins)
                            _fact(Icons.public, o.label.of(gu)),
                          for (final h in bird.habitats)
                            _fact(Icons.water_drop_outlined, h.label.of(gu)),
                        ],
                      ),
                      const SizedBox(height: 44),
                      Text(
                        bird.about.of(gu),
                        style: Kiosk.body(40).copyWith(height: 1.5),
                      ),
                      const Spacer(),
                      // Disabled until a recording is added.
                      Opacity(
                        opacity: 0.5,
                        child: GlassPill(
                          icon: Icons.volume_up,
                          label: c.t(
                            'Bird call (coming soon)',
                            'પક્ષીનો અવાજ (ટૂંક સમયમાં)',
                          ),
                          fontSize: 30,
                          height: 96,
                        ),
                      ),
                      const SizedBox(height: 24),
                      GlassPill(
                        icon: Icons.arrow_back,
                        label: c.t('Back', 'પાછા'),
                        fontSize: 30,
                        height: 96,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _fact(IconData icon, String label) =>
      GlassPill(icon: icon, label: label, fontSize: 24, height: 56);
}
