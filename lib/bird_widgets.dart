// The "Explore the Birds" section (heading, search bar, Sort, Filter, card
// grid), the bird card and the glass sheets (Filter, Help, bird details).

import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'bird_audio.dart';
import 'birds.dart';
import 'guide.dart';
import 'kiosk_controller.dart';
import 'theme.dart';

/// Heading with the language and Home buttons, then the search bar with Sort
/// and Filter beside it. [controlsHeight] is its height; the home page keeps
/// that much room for it and draws it pinned on top.
const controlsHeight = 92 + 32 + 92.0;

class BirdControls extends StatelessWidget {
  const BirdControls({
    super.key,
    required this.controller,
    required this.pinned,
  });

  final KioskController controller;

  /// 0 to 1: how far the bar has reached the top of the screen. The language
  /// and Home buttons fade in with it.
  final double pinned;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final filters = c.filter.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 92,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  c.t('Explore the Birds', 'પક્ષીઓ જુઓ'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Kiosk.serif(61),
                ),
              ),
              // The three-dots menu (Language, Home) shows once the bar is pinned.
              // (At the start the language button is in the top bar.)
              Opacity(
                opacity: pinned,
                child: IgnorePointer(
                  ignoring: pinned < 0.5,
                  child: _MoreMenu(controller: c),
                ),
              ),
            ],
          ),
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
            // Sort: the icon flips upside down for Z–A.
            guideTarget(
              GuideTarget.sort,
              Semantics(
                button: true,
                label: c.ascending
                    ? c.t('Sort A to Z', 'ક્રમ A થી Z')
                    : c.t('Sort Z to A', 'ક્રમ Z થી A'),
                child: GlassCircle(
                  key: const Key('sort'),
                  size: 92,
                  onTap: c.toggleSort,
                  child: AnimatedRotation(
                    key: Key(c.ascending ? 'sort-az' : 'sort-za'),
                    turns: c.ascending ? 0 : 0.5,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      Icons.sort_by_alpha,
                      size: 44,
                      color: Kiosk.cream,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Filter: a small number shows how many filters are on.
            guideTarget(
              GuideTarget.filter,
              Semantics(
                button: true,
                label: c.t('Filter', 'ફિલ્ટર'),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GlassCircle(
                      key: const Key('filter'),
                      size: 92,
                      onTap: () => openFilterSheet(context, c),
                      child: Icon(Icons.tune, size: 44, color: Kiosk.cream),
                    ),
                    if (filters > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: IgnorePointer(
                          child: Container(
                            key: const Key('filter-count'),
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Kiosk.cream,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$filters',
                              style: Kiosk.sans(
                                26,
                                color: Kiosk.ink,
                                weight: FontWeight.w600,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The three-dots button: a small glass menu with Language and Home.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Builder(
      builder: (context) => Semantics(
        button: true,
        label: c.t('More', 'વધુ'),
        child: GlassCircle(
          key: const Key('more-menu'),
          size: 92,
          onTap: () async {
            // Positions are measured inside the page (the page is scaled to
            // the screen, so screen coordinates would be wrong).
            final box = context.findRenderObject()! as RenderBox;
            final overlay =
                Overlay.of(context).context.findRenderObject()! as RenderBox;
            final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
            final right = overlay.size.width - origin.dx - box.size.width;
            final top = origin.dy + box.size.height + 14;
            final choice = await showGeneralDialog<String>(
              context: context,
              barrierDismissible: true,
              barrierLabel: c.t('Close', 'બંધ કરો'),
              barrierColor: Colors.transparent,
              transitionDuration: const Duration(milliseconds: 180),
              pageBuilder: (context, _, _) => Stack(
                children: [
                  Positioned(
                    right: right,
                    top: top,
                    child: _MenuCard(controller: c),
                  ),
                ],
              ),
              transitionBuilder: (context, anim, _, child) {
                final curved = CurvedAnimation(
                  parent: anim,
                  curve: Curves.easeOutCubic,
                );
                return FadeTransition(
                  opacity: curved,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.88, end: 1.0).animate(curved),
                    alignment: Alignment.topRight,
                    child: child,
                  ),
                );
              },
            );
            if (choice == 'language') c.setGujarati(!c.gujarati);
            if (choice == 'home') c.goHome();
          },
          child: Icon(Icons.more_vert, size: 52, color: Kiosk.cream),
        ),
      ),
    );
  }
}

/// The card that opens from the three-dots button.
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: 540,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(52),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 60,
              offset: const Offset(0, 24),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(52),
          child: Frosted(
            sigma: 30,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Kiosk.sheet.withValues(alpha: Kiosk.lite ? 0.98 : 0.86),
                borderRadius: BorderRadius.circular(52),
                border: Border.all(
                  color: Kiosk.light ? Kiosk.greenEdge : Kiosk.edge(0.22),
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MenuRow(
                      value: 'language',
                      icon: Icons.translate,
                      label: c.gujarati ? 'English' : 'ગુજરાતી',
                      hint: c.gujarati ? 'EN' : 'ગુ',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 4,
                      ),
                      child: Divider(
                        height: 2,
                        thickness: 1.5,
                        color: Kiosk.edge(0.14),
                      ),
                    ),
                    _MenuRow(
                      value: 'home',
                      icon: Icons.home_outlined,
                      label: c.t('Home', 'હોમ'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.value,
    required this.icon,
    required this.label,
    this.hint,
  });

  final String value;
  final IconData icon;
  final String label;

  /// A small tag at the end of the row (the language code).
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('menu-$value'),
      borderRadius: BorderRadius.circular(38),
      onTap: () => Navigator.of(context).pop(value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 24, 14),
        child: Row(
          children: [
            // The icon sits in a round light-green chip.
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8DBF7A).withValues(alpha: 0.35),
              ),
              child: Icon(icon, size: 42, color: Kiosk.cream),
            ),
            const SizedBox(width: 26),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Kiosk.sans(40, weight: FontWeight.w500, height: 1.1),
              ),
            ),
            if (hint != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Kiosk.edge(0.3), width: 1.5),
                ),
                child: Text(
                  hint!,
                  style: Kiosk.sans(
                    28,
                    color: Kiosk.sage,
                    weight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The 2- or 3-column grid of bird cards.
class BirdGrid extends StatelessWidget {
  const BirdGrid({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final shown = c.stagedBirds;
    final cols = c.columns;
    final gap = cols > 2 ? 22.0 : 30.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown.isEmpty)
          _NoMatches(controller: c)
        else
          guideTarget(
            GuideTarget.birdList,
            Column(
              children: [
                for (var i = 0; i < shown.length; i += cols) ...[
                  if (i > 0) SizedBox(height: gap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var j = 0; j < cols; j++) ...[
                        if (j > 0) SizedBox(width: gap),
                        Expanded(
                          child: i + j < shown.length
                              ? _FadeIn(
                                  // The first cards show at once; later ones
                                  // fade in when they are added.
                                  enabled: i + j >= c.firstCards,
                                  child: BirdCard(
                                    bird: shown[i + j],
                                    controller: c,
                                    first: i + j == 0,
                                    compact: cols > 2,
                                  ),
                                )
                              : const SizedBox(),
                        ),
                      ],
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

/// Fades its child in the first time it is built.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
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
  void initState() {
    super.initState();
    widget.controller.addListener(_sync);
  }

  /// Keeps the box in step when the search is cleared from outside (the
  /// idle reset).
  void _sync() {
    if (widget.controller.query != _text.text) {
      _text.text = widget.controller.query;
    }
  }

  /// Can only take focus right after the visitor touches the search bar.
  /// Otherwise Flutter hands focus back to it whenever a sheet or the bird
  /// card closes, which opened the keyboard by itself.
  late final FocusNode _focus = FocusNode(canRequestFocus: false)
    ..addListener(() {
      if (!_focus.hasFocus) _focus.canRequestFocus = false;
    });

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _allowFocus(PointerDownEvent _) => _focus.canRequestFocus = true;

  void _clear() {
    _text.clear();
    widget.controller.setQuery('');
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Listener(
      onPointerDown: _allowFocus,
      child: Glass(
        onTap: () => _focus.requestFocus(),
        padding: const EdgeInsets.only(left: 30, right: 10),
        child: SizedBox(
          height: 92,
          child: Row(
            children: [
              Icon(Icons.search, size: 42, color: Kiosk.sage),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const Key('search-field'),
                  controller: _text,
                  focusNode: _focus,
                  onChanged: c.setQuery,
                  textInputAction: TextInputAction.search,
                  onTapOutside: (_) => _focus.unfocus(),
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
                  child: SizedBox.square(
                    dimension: 72,
                    child: Icon(Icons.close, size: 38, color: Kiosk.cream),
                  ),
                ),
            ],
          ),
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
    this.compact = false,
  });

  final Bird bird;
  final KioskController controller;

  /// The first card in the list; the guided tour points at it.
  final bool first;

  /// Smaller text and buttons for the 3-column layout.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    void open() => openBirdSheet(context, bird, c);
    final k = compact ? 0.68 : 1.0;
    final radius = 50.0 * k;

    Widget mark(GuideTarget target, Widget child) =>
        first ? guideTarget(target, child) : child;

    return mark(
      GuideTarget.firstCard,
      AspectRatio(
        aspectRatio: compact ? 0.74 : 0.86,
        child: Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Kiosk.light
                  ? Kiosk.greenEdge
                  : Colors.white.withValues(alpha: 0.22),
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Painted once and kept as a cached layer while scrolling.
                RepaintBoundary(
                  child: BirdPicture(
                    photo: bird.photo,
                    cacheWidth: Kiosk.lite ? 420 : 600,
                  ),
                ),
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
                  left: 28 * k,
                  right: 112 * k,
                  bottom: 28 * k,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bird.name.of(c.gujarati),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Kiosk.serif(
                          44 * k,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8 * k),
                      Text(
                        bird.scientific,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Kiosk.sans(
                          30 * k,
                          color: Kiosk.onPhotoSub,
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
                  right: 24 * k,
                  top: 24 * k,
                  child: GlassPill(
                    label: bird.status.label.of(c.gujarati),
                    fontSize: 30 * k,
                    height: 70 * k,
                  ),
                ),
                Positioned(
                  right: 26 * k,
                  bottom: 28 * k,
                  child: Material(
                    color: Kiosk.cream,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: open,
                      child: SizedBox.square(
                        dimension: 76 * k,
                        child: Icon(
                          Icons.arrow_forward,
                          size: 40 * k,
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
    color: Kiosk.edge(0.3),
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
        child: Frosted(
          sigma: 36,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Kiosk.sheet.withValues(alpha: Kiosk.lite ? 0.94 : 0.72),
              border: Border(top: BorderSide(color: Kiosk.edge(0.2))),
            ),
            child: Padding(
              // Stay above the keyboard (staff password).
              padding: EdgeInsets.fromLTRB(
                60,
                28,
                60,
                48 + bottom + MediaQuery.viewInsetsOf(context).bottom,
              ),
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
          _t('Eating habit', 'ખોરાક'),
          Diet.values,
          (d) => d.label,
          _draft.diets,
          (s) => _draft.copyWith(diets: s),
        ),
        group(
          _t('Extinction risk', 'લુપ્ત થવાનું જોખમ'),
          Conservation.values,
          (c) => c.label,
          _draft.conservation,
          (s) => _draft.copyWith(conservation: s),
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
      color: selected ? Kiosk.cream : Kiosk.edge(0.08),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? Kiosk.cream : Kiosk.edge(0.28),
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
            'The A–Z button sorts the birds A–Z or Z–A.',
            'ક્રમ પક્ષીઓને A–Z અથવા Z–A ક્રમમાં ગોઠવે છે.',
          ),
        ),
        tip(
          Icons.tune,
          c.t(
            'The sliders button filters by origin, season, migration, diet or extinction risk.',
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

/// The bird sheet's back button. It is clear glass at the top; once the
/// page is scrolled up under it, it turns solid dark so it stays easy to see.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.scroll});

  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final solid = Kiosk.light ? Kiosk.cream : Kiosk.sheet;
    final icon = Kiosk.light ? Kiosk.ink : Kiosk.cream;
    return ListenableBuilder(
      listenable: scroll,
      builder: (context, _) {
        final t = scroll.hasClients
            ? (scroll.offset / 120).clamp(0.0, 1.0)
            : 0.0;
        return Stack(
          alignment: Alignment.center,
          children: [
            GlassCircle(
              key: const Key('back'),
              size: 100,
              onTap: () => Navigator.of(context).pop(),
              child: const SizedBox(),
            ),
            IgnorePointer(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: solid.withValues(alpha: t),
                  border: Border.all(color: Kiosk.edge(0.25 * t), width: 1.5),
                ),
              ),
            ),
            IgnorePointer(
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 40,
                color: Color.lerp(Kiosk.cream, icon, t),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A down arrow at the bottom of the bird sheet while it is still at the top.
/// It fades away once the visitor scrolls; tapping it scrolls down.
class _MoreBelow extends StatefulWidget {
  const _MoreBelow({required this.scroll});

  final ScrollController scroll;

  @override
  State<_MoreBelow> createState() => _MoreBelowState();
}

class _MoreBelowState extends State<_MoreBelow>
    with SingleTickerProviderStateMixin {
  late final _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.scroll,
      builder: (context, _) {
        final atTop = !widget.scroll.hasClients || widget.scroll.offset < 40;
        return IgnorePointer(
          ignoring: !atTop,
          child: AnimatedOpacity(
            opacity: atTop ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: Center(
              child: GestureDetector(
                key: const Key('more-below'),
                onTap: () {
                  if (!widget.scroll.hasClients) return;
                  widget.scroll.animateTo(
                    widget.scroll.offset + 700,
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOut,
                  );
                },
                child: AnimatedBuilder(
                  animation: _bounce,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, 14 * _bounce.value),
                    child: child,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Kiosk.cream,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: SizedBox.square(
                      dimension: 84,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 60,
                        color: Kiosk.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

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
  // Once the sheet is up, add the rest of the birds behind it.
  controller.loadRestSoon();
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
        if (n.extent >= 0.97) Guide.instance.sheetExpanded();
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
            // The glass turns solid as the sheet is pulled up, so the page
            // behind no longer shows through the top.
            final solid = ((extent - _sheetStart) / (0.94 - _sheetStart)).clamp(
              0.0,
              1.0,
            );
            // The whole sheet is what the guided tour's swipe step shows.
            return guideTarget(
              GuideTarget.sheet,
              ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(72 * (1 - full)),
                ),
                child: Frosted(
                  sigma: 34,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.lerp(
                            Kiosk.sheetTint.withValues(
                              alpha: Kiosk.light ? 0.8 : 0.7,
                            ),
                            Kiosk.sheet,
                            solid,
                          )!,
                          Color.lerp(
                            Kiosk.sheet.withValues(
                              alpha: Kiosk.lite ? 0.98 : 0.94,
                            ),
                            Kiosk.sheet,
                            solid,
                          )!,
                        ],
                        stops: const [0, 0.5],
                      ),
                      border: Border(
                        top: BorderSide(color: Kiosk.edge(0.22 * (1 - full))),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.only(top: pad.top * full),
                            child: child,
                          ),
                        ),
                        // The back button stays put while the page scrolls.
                        Positioned(
                          left: 50,
                          top: 88 + pad.top * full,
                          child: guideTarget(
                            GuideTarget.sheetBack,
                            _BackButton(scroll: scroll),
                          ),
                        ),
                        // At first, a bouncing arrow says there is more below.
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: pad.bottom + 24,
                          child: _MoreBelow(scroll: scroll),
                        ),
                      ],
                    ),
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
    final migratory = bird.status == Status.migratory;

    return [
      const SizedBox(height: 28),
      Center(child: sheetHandle()),
      // Picture with the buttons, badge, name and bird call over it.
      SizedBox(
        height: 960,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 880,
              // The scene fades out at the top and bottom, so it melts into
              // the glass card with no edge; the bird itself stays whole.
              child: BirdPicture(
                photo: bird.photo,
                cacheWidth: 1080,
                width: 0.92,
                height: 0.58,
                lift: -0.25,
                fade: true,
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
                          // No line limit: a limit clipped the bottom of
                          // long names. Line height leaves room for g, p, y
                          // and Gujarati marks.
                          style: Kiosk.serif(
                            92,
                            weight: FontWeight.w500,
                            height: 1.2,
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _BirdCall(bird: bird, controller: c),
                  ),
                ],
              ),
            ),
          ],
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
              style: Kiosk.sans(
                42,
                color: Kiosk.heroSubtitle,
                weight: FontWeight.w300,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 48),
            _DetailsCard(bird: bird, controller: c),
            const SizedBox(height: 48),
            _FunFact(bird: bird, controller: c),
          ],
        ),
      ),
    ];
  }
}

/// Play button and sound wave. Nothing is loaded until the visitor taps play.
class _BirdCall extends StatefulWidget {
  const _BirdCall({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  State<_BirdCall> createState() => _BirdCallState();
}

class _BirdCallState extends State<_BirdCall> {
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
  void dispose() {
    // Stop the call when the bird page closes.
    Future.microtask(BirdAudio.instance.stop);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audio = widget.bird.audio;
    if (audio == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: BirdAudio.instance,
      builder: (context, _) {
        final playing = BirdAudio.instance.playing == audio;
        return GestureDetector(
          key: const Key('bird-call'),
          behavior: HitTestBehavior.opaque,
          onTap: () => BirdAudio.instance.toggle(audio),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                        border: Border.all(color: Kiosk.edge(0.35), width: 1.5),
                      ),
                      child: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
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
                          color: Kiosk.cream.withValues(
                            alpha: playing ? 1 : 0.5,
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                playing
                    ? widget.controller.t('Playing…', 'વાગે છે…')
                    : widget.controller.t(
                        'Listen to its call',
                        'તેનો અવાજ સાંભળો',
                      ),
                style: Kiosk.sans(30, color: Kiosk.cream),
              ),
            ],
          ),
        );
      },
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
                    style: Kiosk.sans(
                      30,
                      color: Kiosk.brandSubtitle,
                      weight: FontWeight.w700,
                    ),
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
      color: Kiosk.edge(0.18),
    );

    return Glass(
      tint: 0.08,
      radius: 60,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 34),
      child: Row(
        children: [
          fact(
            Icons.calendar_month_outlined,
            c.t('Arrives', 'આવે છે'),
            bird.arrives.of(gu),
          ),
          divider(),
          fact(
            Icons.location_on_outlined,
            c.t('Comes From', 'ક્યાંથી આવે'),
            bird.origins.map((o) => o.label.of(gu)).join(', '),
          ),
          divider(),
          fact(
            Icons.straighten,
            c.t('Distance', 'અંતર'),
            bird.distance.of(gu).split('(').first.trim(),
          ),
        ],
      ),
    );
  }
}

/// Where it starts, what it eats and how it is doing as a species.
class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;

    Widget row(IconData icon, String title, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 52, color: Kiosk.cream),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Kiosk.sans(
                    30,
                    color: Kiosk.brandSubtitle,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: Kiosk.sans(36, weight: FontWeight.w500, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Glass(
      tint: 0.08,
      radius: 60,
      padding: const EdgeInsets.fromLTRB(44, 28, 44, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(
            Icons.flight_takeoff,
            c.t('Starts migrating', 'સ્થળાંતર શરૂ'),
            '${bird.startMonth.of(c.gujarati)} · ${bird.startLocation.of(c.gujarati)}',
          ),
          row(
            Icons.restaurant_outlined,
            c.t('Eating habit', 'ખોરાક'),
            bird.dietText.of(c.gujarati),
          ),
          row(
            Icons.shield_outlined,
            c.t('Extinction risk', 'લુપ્ત થવાનું જોખમ'),
            bird.conservationText.of(c.gujarati),
          ),
          row(
            Icons.trending_up,
            c.t('Population trend', 'વસ્તીનું વલણ'),
            bird.trend.of(c.gujarati),
          ),
          row(
            Icons.public,
            c.t('World population', 'વિશ્વની વસ્તી'),
            bird.population.of(c.gujarati),
          ),
          row(Icons.straighten, c.t('Size', 'કદ'), bird.size.of(c.gujarati)),
          row(
            Icons.monitor_weight_outlined,
            c.t('Weight', 'વજન'),
            bird.weight.of(c.gujarati),
          ),
          row(
            Icons.egg_outlined,
            c.t('Breeding season', 'પ્રજનન ઋતુ'),
            bird.breeding.of(c.gujarati),
          ),
          row(
            Icons.favorite_border,
            c.t('Mating season', 'સમાગમ ઋતુ'),
            bird.mating.of(c.gujarati),
          ),
          row(
            Icons.park_outlined,
            c.t('Preferred habitat', 'પસંદગીનું રહેઠાણ'),
            bird.habitat.of(c.gujarati),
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
          Padding(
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
          // A small picture of the bird that fades into the glass, kept
          // inside the card's border.
          Container(
            width: 200,
            height: 168,
            margin: const EdgeInsets.fromLTRB(0, 18, 22, 18),
            child: ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                colors: [Colors.transparent, Colors.white],
                stops: [0, 0.45],
              ).createShader(rect),
              blendMode: BlendMode.dstIn,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: BirdPicture(
                  photo: bird.photo,
                  cacheWidth: 400,
                  width: 0.92,
                  height: 0.92,
                  lift: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
