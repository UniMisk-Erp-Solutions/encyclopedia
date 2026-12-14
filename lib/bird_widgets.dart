// The "Explore the Birds" section (heading, search bar, Sort, Filter, card
// grid), the bird card, the glass sheets (Filter, Help, bird details) and the
// map page.

import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'birds.dart';
import 'guide.dart';
import 'kiosk_controller.dart';
import 'theme.dart';
import 'wetland_map.dart';

/// Heading, then the search bar with Sort and Filter beside it, then the
/// 2-column grid of bird cards.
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
                style: Kiosk.serif(61),
              ),
            ),
            Text(
              c.t('${shown.length} birds', '${shown.length} પક્ષી'),
              style: Kiosk.sans(30, color: Kiosk.sage),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: guideTarget(
                GuideTarget.search,
                _SearchField(controller: c),
              ),
            ),
            const SizedBox(width: 16),
            guideTarget(
              GuideTarget.sort,
              GlassPill(
                key: const Key('sort'),
                icon: Icons.swap_vert,
                label: c.ascending ? 'A–Z' : 'Z–A',
                onTap: c.toggleSort,
              ),
            ),
            const SizedBox(width: 16),
            guideTarget(
              GuideTarget.filter,
              GlassPill(
                key: const Key('filter'),
                icon: Icons.tune,
                label: filters == 0
                    ? c.t('Filter', 'ફિલ્ટર')
                    : c.t('Filter · $filters', 'ફિલ્ટર · $filters'),
                highlighted: filters > 0,
                onTap: () => openFilterSheet(context, c),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        if (shown.isEmpty)
          _NoMatches(controller: c)
        else
          guideTarget(
            GuideTarget.birdList,
            Column(
              children: [
                for (var i = 0; i < shown.length; i += 2) ...[
                  if (i > 0) const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: BirdCard(
                          bird: shown[i],
                          controller: c,
                          first: i == 0,
                        ),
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
            ),
          ),
      ],
    );
  }
}

/// The glass search bar. Results update as you type; × clears it.
class _SearchField extends StatefulWidget {
  const _SearchField({required this.controller});

  final KioskController controller;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final _text = TextEditingController(text: widget.controller.query);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.controller.setQuery('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Glass(
      padding: const EdgeInsets.only(left: 30, right: 10),
      child: SizedBox(
        height: 92,
        child: Row(
          children: [
            const Icon(Icons.search, size: 42, color: Kiosk.sage),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                key: const Key('search-field'),
                controller: _text,
                onChanged: c.setQuery,
                textInputAction: TextInputAction.search,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                cursorColor: Kiosk.cream,
                style: Kiosk.sans(36),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: c.t('Search birds', 'પક્ષી શોધો'),
                  hintStyle: Kiosk.sans(36, color: Kiosk.sage),
                ),
              ),
            ),
            if (c.query.isNotEmpty)
              GestureDetector(
                key: const Key('clear-search'),
                behavior: HitTestBehavior.opaque,
                onTap: _clear,
                child: const SizedBox.square(
                  dimension: 72,
                  child: Icon(Icons.close, size: 38, color: Kiosk.cream),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches({required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 120),
      child: Column(
        children: [
          Text(
            c.query.trim().isNotEmpty
                ? c.t('No birds found.', 'કોઈ પક્ષી મળ્યું નથી.')
                : c.t(
                    'No birds match these filters.',
                    'આ ફિલ્ટર સાથે કોઈ પક્ષી મળ્યું નથી.',
                  ),
            textAlign: TextAlign.center,
            style: Kiosk.sans(38, color: Kiosk.sage),
          ),
          if (c.filter.count > 0) ...[
            const SizedBox(height: 32),
            GlassPill(
              icon: Icons.close,
              label: c.t('Clear filters', 'ફિલ્ટર દૂર કરો'),
              onTap: () => c.setFilter(const BirdFilter()),
            ),
          ],
        ],
      ),
    );
  }
}

class BirdCard extends StatelessWidget {
  const BirdCard({
    super.key,
    required this.bird,
    required this.controller,
    this.first = false,
  });

  final Bird bird;
  final KioskController controller;

  /// The first card in the list; the guided tour points at it.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final favourite = c.isFavourite(bird);
    void open() => openBirdSheet(context, bird, c);
    const radius = 50.0;

    Widget mark(GuideTarget target, Widget child) =>
        first ? guideTarget(target, child) : child;

    return mark(
      GuideTarget.firstCard,
      AspectRatio(
        aspectRatio: 0.86,
        child: Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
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
                        Colors.black.withValues(alpha: 0.12),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.8),
                      ],
                      stops: const [0, 0.35, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  right: 112,
                  bottom: 28,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bird.name.of(c.gujarati),
                        maxLines: 2,
                        style: Kiosk.serif(
                          44,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bird.scientific,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Kiosk.sans(
                          30,
                          color: Kiosk.scientific,
                          style: FontStyle.italic,
                          height: 1.2,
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
                  left: 24,
                  top: 24,
                  child: GlassPill(
                    label: bird.status.label.of(c.gujarati),
                    fontSize: 30,
                    height: 70,
                  ),
                ),
                Positioned(
                  right: 24,
                  top: 24,
                  child: mark(
                    GuideTarget.firstHeart,
                    GlassCircle(
                      size: 72,
                      onTap: () => c.toggleFavourite(bird),
                      child: Icon(
                        favourite ? Icons.favorite : Icons.favorite_border,
                        size: 40,
                        color: favourite
                            ? const Color(0xFFF08A9A)
                            : Kiosk.cream,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 26,
                  bottom: 28,
                  child: Material(
                    color: Kiosk.cream,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: open,
                      child: const SizedBox.square(
                        dimension: 76,
                        child: Icon(
                          Icons.arrow_forward,
                          size: 40,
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
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Glass sheets
// ---------------------------------------------------------------------------

/// The drag-handle pill at the top of a sheet.
Widget sheetHandle() => Container(
  width: 110,
  height: 12,
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: 0.3),
    borderRadius: BorderRadius.circular(6),
  ),
);

/// Opens a frosted-glass bottom sheet.
Future<T?> showGlassSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 1080),
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (context) {
      final bottom = MediaQuery.paddingOf(context).bottom;
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(64)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Kiosk.sheet.withValues(alpha: 0.72),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(60, 28, 60, 48 + bottom),
              child: SingleChildScrollView(child: builder(context)),
            ),
          ),
        ),
      );
    },
  );
}

Future<void> openFilterSheet(
  BuildContext context,
  KioskController controller,
) async {
  final result = await showGlassSheet<BirdFilter>(
    context,
    (_) => FilterSheet(controller: controller),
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
        padding: const EdgeInsets.only(bottom: 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Kiosk.serif(44)),
            const SizedBox(height: 22),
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: sheetHandle()),
        const SizedBox(height: 40),
        Text(_t('Filter birds', 'પક્ષી ફિલ્ટર કરો'), style: Kiosk.serif(66)),
        const SizedBox(height: 44),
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
        Row(
          children: [
            TextButton(
              onPressed: _draft.count == 0
                  ? null
                  : () => setState(() => _draft = const BirdFilter()),
              style: TextButton.styleFrom(
                foregroundColor: Kiosk.cream,
                textStyle: Kiosk.sans(36, weight: FontWeight.w500),
                minimumSize: const Size(0, 110),
                padding: const EdgeInsets.symmetric(horizontal: 30),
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
                  minimumSize: const Size.fromHeight(110),
                  textStyle: Kiosk.sans(38, weight: FontWeight.w600),
                ),
                child: Text(_t('Show $matches birds', '$matches પક્ષી બતાવો')),
              ),
            ),
          ],
        ),
      ],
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
      color: selected ? Kiosk.cream : Colors.white.withValues(alpha: 0.08),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? Kiosk.cream : Colors.white.withValues(alpha: 0.28),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34),
          child: SizedBox(
            height: 84,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check, size: 36, color: color),
                  const SizedBox(width: 10),
                ],
                Text(
                  label,
                  style: Kiosk.sans(33, color: color, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How to use the kiosk, opened from the Help button.
void openHelpSheet(BuildContext context, KioskController controller) {
  final c = controller;
  Widget tip(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Row(
      children: [
        Glass(
          tint: 0.1,
          child: SizedBox.square(
            dimension: 92,
            child: Icon(icon, size: 44, color: Kiosk.cream),
          ),
        ),
        const SizedBox(width: 30),
        Expanded(
          child: Text(text, style: Kiosk.sans(36, color: Kiosk.heroSubtitle)),
        ),
      ],
    ),
  );

  showGlassSheet<void>(
    context,
    (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: sheetHandle()),
        const SizedBox(height: 40),
        Text(
          c.t('How to use this kiosk', 'આ કિઓસ્ક કેવી રીતે વાપરવું'),
          style: Kiosk.serif(66),
        ),
        const SizedBox(height: 44),
        tip(
          Icons.touch_app_outlined,
          c.t(
            'Tap a bird card to learn about it. Drag the card up to read '
                'more, or tap back to return to the list.',
            'પક્ષી વિશે જાણવા તેના કાર્ડ પર ટૅપ કરો. વધુ વાંચવા કાર્ડને ઉપર '
                'ખેંચો, અથવા યાદીમાં પાછા જવા પાછળ ટૅપ કરો.',
          ),
        ),
        tip(
          Icons.swap_vert,
          c.t(
            'Sort puts the birds in A–Z or Z–A order.',
            'ક્રમ પક્ષીઓને A–Z અથવા Z–A ક્રમમાં ગોઠવે છે.',
          ),
        ),
        tip(
          Icons.tune,
          c.t(
            'Filter by origin, season, migration or habitat.',
            'મૂળ, ઋતુ, સ્થળાંતર કે રહેઠાણ પ્રમાણે ફિલ્ટર કરો.',
          ),
        ),
        tip(
          Icons.search,
          c.t(
            'Type in the search bar to find a bird by its name.',
            'નામ વડે પક્ષી શોધવા શોધ બારમાં લખો.',
          ),
        ),
        tip(
          Icons.favorite_border,
          c.t(
            'Tap the heart on birds you like.',
            'ગમતા પક્ષી પર હૃદય ટૅપ કરો.',
          ),
        ),
        tip(
          Icons.question_mark_rounded,
          c.t(
            'The ? button starts a step-by-step guided tour.',
            '? બટન પગલાવાર માર્ગદર્શન શરૂ કરે છે.',
          ),
        ),
        tip(
          Icons.translate,
          c.t(
            'ગુ / EN switches between Gujarati and English.',
            'ગુ / EN થી ગુજરાતી અને અંગ્રેજી વચ્ચે બદલો.',
          ),
        ),
        tip(
          Icons.location_on_outlined,
          c.t(
            '"Explore on Map" on a bird\'s card shows where you are in the '
                'sanctuary.',
            'પક્ષીના કાર્ડ પરનું "નકશામાં જુઓ" બતાવે છે કે તમે અભયારણ્યમાં '
                'ક્યાં છો.',
          ),
        ),
        const SizedBox(height: 20),
        Text(c.t('About Nal Sarovar', 'નળ સરોવર વિશે'), style: Kiosk.serif(50)),
        const SizedBox(height: 20),
        // Draft text: have the sanctuary staff check it.
        Text(
          c.t(
            'Nal Sarovar is a large, shallow lake and marshland about 60 km '
                'west of Ahmedabad. It has been a bird sanctuary since 1969 '
                'and a Ramsar wetland of international importance since 2012. '
                'Every winter it fills with migratory birds from Central Asia, '
                'Siberia and Europe.',
            'નળ સરોવર અમદાવાદથી લગભગ 60 કિમી પશ્ચિમે આવેલું મોટું, છીછરું '
                'સરોવર અને કળણ વિસ્તાર છે. તે 1969થી પક્ષી અભયારણ્ય છે અને '
                '2012થી આંતરરાષ્ટ્રીય મહત્ત્વની રામસર ભેજભૂમિ છે. દર શિયાળે '
                'મધ્ય એશિયા, સાઇબિરીયા અને યુરોપથી સ્થળાંતરી પક્ષીઓ અહીં આવે છે.',
          ),
          style: Kiosk.sans(34, color: Kiosk.heroSubtitle, height: 1.5),
        ),
        const SizedBox(height: 32),
        Text(
          c.t(
            'Need more help? Please ask the staff at the visitor centre.',
            'વધુ મદદ જોઈએ? મુલાકાતી કેન્દ્રના સ્ટાફને પૂછો.',
          ),
          style: Kiosk.sans(32, color: Kiosk.sage),
        ),
        const SizedBox(height: 40),
        FilledButton(
          key: const Key('close-help'),
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: Kiosk.cream,
            foregroundColor: Kiosk.ink,
            minimumSize: const Size.fromHeight(110),
            textStyle: Kiosk.sans(38, weight: FontWeight.w600),
          ),
          child: Text(c.t('Got it', 'સમજાયું')),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Bird details sheet
// ---------------------------------------------------------------------------

/// How much of the screen the bird sheet covers when it opens.
const _sheetStart = 0.68;

/// Opens the bird's details as a glass sheet that slides up from the bottom
/// over whatever is on screen. Dragging it up makes it full screen; back (or
/// dragging it down) closes it and leaves the list exactly where it was.
void openBirdSheet(
  BuildContext context,
  Bird bird,
  KioskController controller,
) {
  FocusScope.of(context).unfocus();
  Guide.instance.birdOpened();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 1080),
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => BirdSheet(bird: bird, controller: controller),
  ).whenComplete(Guide.instance.birdClosed);
}

class BirdSheet extends StatefulWidget {
  const BirdSheet({super.key, required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  State<BirdSheet> createState() => _BirdSheetState();
}

class _BirdSheetState extends State<BirdSheet> {
  /// How much of the screen the sheet covers (0 to 1).
  final _extent = ValueNotifier<double>(_sheetStart);

  @override
  void dispose() {
    _extent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (n) {
        _extent.value = n.extent;
        return false;
      },
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: _sheetStart,
        minChildSize: 0.3,
        maxChildSize: 1,
        snap: true,
        snapSizes: const [_sheetStart],
        builder: (context, scroll) => ValueListenableBuilder<double>(
          valueListenable: _extent,
          // Near full screen, the corners square off and the content moves
          // down out of the status bar.
          builder: (context, extent, child) {
            final full = ((extent - 0.9) / 0.1).clamp(0.0, 1.0);
            return ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(72 * (1 - full)),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 34, sigmaY: 34),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF2E3624).withValues(alpha: 0.7),
                        Kiosk.sheet.withValues(alpha: 0.94),
                      ],
                      stops: const [0, 0.5],
                    ),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(
                          alpha: 0.22 * (1 - full),
                        ),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(top: pad.top * full),
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => ListView(
              controller: scroll,
              // Build everything so the guided tour can find any part.
              scrollCacheExtent: const ScrollCacheExtent.pixels(4000),
              padding: EdgeInsets.only(bottom: pad.bottom + 60),
              children: _content(context),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final bird = widget.bird;
    final c = widget.controller;
    final gu = c.gujarati;
    final favourite = c.isFavourite(bird);
    final migratory = bird.status == Status.migratory;

    return [
      const SizedBox(height: 28),
      Center(child: sheetHandle()),
      // Picture with the buttons, badge, name and bird call over it.
      guideTarget(
        GuideTarget.sheetTop,
        SizedBox(
          height: 960,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 20,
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
                            Colors.black.withValues(alpha: 0.25),
                            Colors.transparent,
                            Kiosk.sheet.withValues(alpha: 0.7),
                            Kiosk.sheet,
                          ],
                          stops: const [0, 0.3, 0.75, 1],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 50,
                right: 50,
                top: 60,
                child: Row(
                  children: [
                    guideTarget(
                      GuideTarget.sheetBack,
                      GlassCircle(
                        key: const Key('back'),
                        size: 100,
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 40,
                          color: Kiosk.cream,
                        ),
                      ),
                    ),
                    const Spacer(),
                    GlassCircle(
                      key: const Key('favourite'),
                      size: 100,
                      onTap: () => c.toggleFavourite(bird),
                      child: Icon(
                        favourite ? Icons.favorite : Icons.favorite_border,
                        size: 48,
                        color: favourite
                            ? const Color(0xFFF08A9A)
                            : Kiosk.cream,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 58,
                right: 58,
                bottom: 0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GlassPill(
                            icon: migratory
                                ? Icons.flight_takeoff
                                : Icons.home_outlined,
                            label: bird.status.label.of(gu),
                            fontSize: 32,
                            height: 76,
                          ),
                          const SizedBox(height: 26),
                          Text(
                            bird.name.of(gu),
                            maxLines: 2,
                            style: Kiosk.serif(
                              100,
                              weight: FontWeight.w500,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            bird.scientific,
                            style: Kiosk.sans(
                              44,
                              color: Kiosk.heroSubtitle,
                              style: FontStyle.italic,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    _BirdCall(controller: c),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 48),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 58),
        child: _FactsRow(bird: bird, controller: c),
      ),
      const SizedBox(height: 64),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 58),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(c.t('About', 'વિશે'), style: Kiosk.serif(66)),
                const SizedBox(width: 28),
                Container(
                  width: 130,
                  height: 2,
                  color: Kiosk.cream.withValues(alpha: 0.4),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              bird.about.of(gu),
              style: Kiosk.sans(42, color: Kiosk.heroSubtitle, height: 1.5),
            ),
            const SizedBox(height: 48),
            _FunFact(bird: bird, controller: c),
            const SizedBox(height: 48),
            guideTarget(
              GuideTarget.sheetMap,
              Glass(
                key: const Key('explore-map'),
                tint: 0.08,
                onTap: () => openMapPage(context, c),
                padding: const EdgeInsets.symmetric(horizontal: 56),
                child: SizedBox(
                  height: 136,
                  child: Row(
                    children: [
                      const Spacer(),
                      const Icon(
                        Icons.location_on_outlined,
                        size: 50,
                        color: Kiosk.cream,
                      ),
                      const SizedBox(width: 22),
                      Text(
                        c.t('Explore on Map', 'નકશામાં જુઓ'),
                        style: Kiosk.sans(44, weight: FontWeight.w500),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward,
                        size: 48,
                        color: Kiosk.cream,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}

/// Play button and sound wave. Disabled until recordings are added.
class _BirdCall extends StatelessWidget {
  const _BirdCall({required this.controller});

  final KioskController controller;

  static const _bars = <double>[
    10,
    18,
    28,
    16,
    38,
    54,
    30,
    62,
    40,
    24,
    46,
    20,
    30,
    14,
    22,
    10,
    16,
    8,
  ];

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.6,
      child: Column(
        children: [
          Glass(
            tint: 0.1,
            padding: const EdgeInsets.fromLTRB(16, 16, 34, 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 56,
                    color: Kiosk.cream,
                  ),
                ),
                const SizedBox(width: 22),
                for (final h in _bars)
                  Container(
                    width: 5,
                    height: h,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: Kiosk.cream.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            controller.t('Call coming soon', 'અવાજ ટૂંક સમયમાં'),
            style: Kiosk.sans(30, color: Kiosk.heroSubtitle),
          ),
        ],
      ),
    );
  }
}

/// Season, where it comes from and where to look for it.
class _FactsRow extends StatelessWidget {
  const _FactsRow({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final gu = c.gujarati;
    final migratory = bird.status == Status.migratory;

    Widget fact(IconData icon, String title, String value) => Expanded(
      child: Row(
        children: [
          Icon(icon, size: 52, color: Kiosk.cream),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: Kiosk.sans(30, color: Kiosk.brandSubtitle),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Kiosk.sans(36, weight: FontWeight.w500, height: 1.2),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    Widget divider() => Container(
      width: 1.5,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: Colors.white.withValues(alpha: 0.18),
    );

    return Glass(
      tint: 0.08,
      radius: 60,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 34),
      child: Row(
        children: [
          fact(
            Icons.calendar_month_outlined,
            migratory
                ? c.t('Migration Season', 'સ્થળાંતર ઋતુ')
                : c.t('Seen', 'જોવા મળે'),
            bird.months.of(gu),
          ),
          divider(),
          fact(
            Icons.location_on_outlined,
            c.t('Found In', 'ક્યાં જોવા મળે'),
            bird.origins.map((o) => o.label.of(gu)).join(', '),
          ),
          divider(),
          fact(
            Icons.park_outlined,
            c.t('Commonly At', 'મોટે ભાગે'),
            bird.habitats.first.label.of(gu),
          ),
        ],
      ),
    );
  }
}

class _FunFact extends StatelessWidget {
  const _FunFact({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Glass(
      tint: 0.08,
      radius: 60,
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(44, 0, 30, 0),
            child: Icon(Icons.lightbulb_outline, size: 60, color: Kiosk.cream),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.t('Fun Facts', 'રસપ્રદ વાત'),
                    style: Kiosk.serif(48, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    bird.funFact.of(c.gujarati),
                    style: Kiosk.sans(
                      34,
                      color: Kiosk.heroSubtitle,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          // A small picture of the bird that fades into the glass.
          SizedBox(
            width: 220,
            height: 200,
            child: ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                colors: [Colors.transparent, Colors.white],
                stops: [0, 0.45],
              ).createShader(rect),
              blendMode: BlendMode.dstIn,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(60),
                ),
                child: BirdPicture(look: bird.look, photo: bird.photo),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Map page
// ---------------------------------------------------------------------------

/// Opens the sanctuary map on top of the bird sheet; back returns to it.
void openMapPage(BuildContext context, KioskController controller) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MapPage(controller: controller)),
  );
}

class MapPage extends StatelessWidget {
  const MapPage({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Kiosk.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 28,
                sigmaY: 28,
                tileMode: TileMode.clamp,
              ),
              child: Image.asset(Kiosk.photo, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(36, pad.top + 28, 36, pad.bottom + 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GlassCircle(
                      key: const Key('map-back'),
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 42,
                        color: Kiosk.cream,
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.t('Sanctuary map', 'અભયારણ્યનો નકશો'),
                            style: Kiosk.serif(66),
                          ),
                          Text(
                            c.t(
                              'An illustration, not to scale.',
                              'આ ચિત્ર છે, માપ પ્રમાણે નથી.',
                            ),
                            style: Kiosk.sans(32, color: Kiosk.sage),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: Glass(
                    dark: true,
                    tint: 0.35,
                    radius: 64,
                    padding: const EdgeInsets.all(20),
                    child: WetlandMap(
                      youAreHere: c.t('You are here', 'તમે અહીં છો'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
