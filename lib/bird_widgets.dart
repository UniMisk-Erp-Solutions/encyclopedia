// The "Explore the Birds" section (heading, search bar, Sort, Filter, card
// grid), the bird card and the glass sheets (Filter, Help, bird details).

import 'dart:convert' show utf8;
import 'dart:math' show min;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import 'art.dart';
import 'bird_audio.dart';
import 'birds.dart';
import 'guide.dart';
import 'kiosk_controller.dart';
import 'bird_card_html.dart';
import 'open_html.dart';
import 'pdf_link.dart';
import 'theme.dart';

/// Heading with the language and Home buttons, then the search bar with Sort
/// and Filter beside it. [controlsHeight] is its height; the home page keeps
/// that much room for it and draws it pinned on top.
const controlsHeight = 92 + 32 + 92.0;

/// A nest holding three eggs, for the breeding season card. A one-colour
/// outline, so it matches the other card icons (white on the dark theme, dark
/// on the light one). Drawn on a 24 x 24 grid with their 2 unit line.
class _NestPainter extends CustomPainter {
  const _NestPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Path egg(double x, double top, double bottom) {
      final h = bottom - top;
      return Path()
        ..moveTo(x, top)
        ..cubicTo(x + 2, top, x + 3.2, top + h * 0.34, x + 3.2, top + h * 0.6)
        ..cubicTo(x + 3.2, top + h * 0.86, x + 1.8, bottom, x, bottom)
        ..cubicTo(
          x - 1.8,
          bottom,
          x - 3.2,
          top + h * 0.86,
          x - 3.2,
          top + h * 0.6,
        )
        ..cubicTo(x - 3.2, top + h * 0.34, x - 2, top, x, top)
        ..close();
    }

    // The eggs stop at the rim; the middle one also passes behind the others.
    final left = egg(7.6, 6, 16);
    final right = egg(16.4, 6, 16);
    canvas.save();
    canvas.clipRect(const Rect.fromLTRB(0, 0, 24, 13));
    canvas.drawPath(left, line);
    canvas.drawPath(right, line);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        egg(12, 3, 14),
        Path.combine(PathOperation.union, left, right),
      ),
      line,
    );
    canvas.restore();

    // The bowl of the nest, with woven twigs across it.
    canvas.drawPath(
      Path()
        ..moveTo(2, 13)
        ..lineTo(22, 13)
        ..cubicTo(21, 18.5, 17.5, 21.5, 12, 21.5)
        ..cubicTo(6.5, 21.5, 3, 18.5, 2, 13)
        ..close(),
      line,
    );
    final twig = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(4.5, 15.5), const Offset(15, 20), twig);
    canvas.drawLine(const Offset(19.5, 15.5), const Offset(9, 20), twig);
  }

  @override
  bool shouldRepaint(_NestPainter old) => old.color != color;
}

/// The Comes From text: the regions, and for India the place too, e.g.
/// "Great Rann of Kutch, India; Central Asia".
String _comesFrom(Bird bird, bool gu) {
  final place = bird.indiaPlace;
  final parts = [
    for (final o in bird.origins)
      if (o == Origin.india && place != null)
        '${place.of(gu)}, ${o.label.of(gu)}'
      else
        o.label.of(gu),
  ];
  return parts.join(place != null ? '; ' : ', ');
}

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
            // Sort: AZ with an up arrow, or ZA with a down arrow.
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
                  // The letters (AZ or ZA) with one arrow beside them: up for
                  // A to Z, down for Z to A.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          c.ascending ? 'AZ' : 'ZA',
                          key: Key(c.ascending ? 'sort-az' : 'sort-za'),
                          style: Kiosk.sans(
                            28,
                            weight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 2),
                        AnimatedRotation(
                          turns: c.ascending ? 0 : 0.5,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOutCubic,
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            size: 34,
                            color: Kiosk.cream,
                          ),
                        ),
                      ],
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
          boxShadow: Kiosk.lite
              ? null
              : [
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
  });

  final String value;
  final IconData icon;
  final String label;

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
    final q = widget.controller.query;
    if (q != _text.text) {
      _text.value = TextEditingValue(
        text: q,
        selection: TextSelection.collapsed(offset: q.length),
      );
    }
  }

  /// Skipped when Flutter looks for something to focus by itself (for example
  /// when a sheet or the bird card closes), which opened the keyboard on its
  /// own. A touch on the box still focuses it, as often as the visitor likes.
  late final FocusNode _focus = FocusNode(skipTraversal: true)
    ..addListener(() {
      widget.controller.setSearchFocus(_focus.hasFocus);
      if (_focus.hasFocus) widget.controller.searchFocused.value++;
    });

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.controller.setQuery('');
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Glass(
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
                // In Gujarati the app's own keyboard is used, so only Gujarati
                // can be typed; the phone's keyboard stays hidden.
                keyboardType: c.gujarati
                    ? TextInputType.none
                    : TextInputType.text,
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

/// The biggest font size (down to [smallest]) at which [text] fits in
/// [maxWidth] without being cut, in at most [maxLines] lines.
double fitFontSize(
  BuildContext context, {
  required String text,
  required double maxWidth,
  required int maxLines,
  required double biggest,
  required double smallest,
  required TextStyle Function(double size) style,
}) {
  final inherited = DefaultTextStyle.of(context).style;
  final scaler = MediaQuery.textScalerOf(context);
  TextPainter layout(String t, double size, double width) => TextPainter(
    text: TextSpan(text: t, style: inherited.merge(style(size))),
    textScaler: scaler,
    maxLines: maxLines,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: width);

  // Each word must fit on its own, or it would be split in the middle. A line
  // may break at a space or after a hyphen.
  final words = text.split(RegExp(r'\s+|(?<=-)'));
  bool fits(double size) {
    for (final word in words) {
      final painter = layout(word, size, double.infinity);
      final wide = painter.width > maxWidth;
      painter.dispose();
      if (wide) return false;
    }
    final painter = layout(text, size, maxWidth);
    final cut = painter.didExceedMaxLines;
    painter.dispose();
    return !cut;
  }

  var size = biggest;
  while (size > smallest) {
    if (fits(size)) return size;
    size -= 1;
  }
  return smallest;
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
                    // Kept above the name so the text does not cover it.
                    height: 0.54,
                    lift: -0.45,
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
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final name = bird.name.of(c.gujarati);
                      final sci = bird.scientificOf(c.gujarati);
                      // Long names get a smaller size so they show in full.
                      final nameSize = fitFontSize(
                        context,
                        text: name,
                        maxWidth: box.maxWidth,
                        maxLines: 2,
                        biggest: 44 * k,
                        smallest: 24 * k,
                        style: (size) => Kiosk.serif(
                          size,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      );
                      final sciSize = fitFontSize(
                        context,
                        text: sci,
                        maxWidth: box.maxWidth,
                        maxLines: 1,
                        biggest: 30 * k,
                        smallest: 23 * k,
                        style: (size) => Kiosk.sans(
                          size,
                          color: Kiosk.onPhotoSub,
                          style: FontStyle.italic,
                          height: 1.2,
                        ),
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Kiosk.serif(
                              nameSize,
                              color: Colors.white,
                              weight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8 * k),
                          Text(
                            sci,
                            // The longest ones wrap instead of being cut.
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Kiosk.sans(
                              sciSize,
                              color: Kiosk.onPhotoSub,
                              style: FontStyle.italic,
                              height: 1.2,
                            ),
                          ),
                        ],
                      );
                    },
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
                    // No backdrop blur: 60 cards would mean 60 blur layers.
                    blur: 0,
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

/// Opens a frosted-glass bottom sheet. With [focus] the page behind is blurred
/// heavily and the sheet is solid, so only the sheet is read (the Help card).
Future<T?> showGlassSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool focus = false,
}) {
  // 1080 on a phone; wider on a desktop window (the canvas is wider there).
  final constraints = BoxConstraints(
    maxWidth: min(MediaQuery.sizeOf(context).width, 1500),
  );
  Widget sheet(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(64)),
      // Solid dark (or light) background: the page behind never shows through.
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Kiosk.sheet,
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
    );
  }

  if (!focus) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      constraints: constraints,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: sheet,
    );
  }
  final navigator = Navigator.of(context);
  final localizations = MaterialLocalizations.of(context);
  return navigator.push(
    _BlurredSheetRoute<T>(
      builder: sheet,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      constraints: constraints,
      backgroundColor: Colors.transparent,
      elevation: 0,
      modalBarrierColor: Colors.black.withValues(alpha: 0.45),
      blurOnLite: true,
    ),
  );
}

Future<void> openFilterSheet(
  BuildContext context,
  KioskController controller,
) async {
  // Each tap in the sheet applies at once, so closing it needs no result.
  await showGlassSheet<void>(
    context,
    (_) => FilterSheet(controller: controller),
  );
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

  /// Shows the choice in the sheet and applies it to the birds straight away.
  void _apply(BirdFilter value) {
    setState(() => _draft = value);
    widget.controller.setFilter(value);
  }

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
                    onTap: () => _apply(update(_toggle(selected, value))),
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
                  : () => _apply(const BirdFilter()),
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
                onPressed: () => Navigator.of(context).pop(),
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
                // Shrinks with an ellipsis if a long label is wider than the
                // sheet (phones).
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Kiosk.sans(
                      33,
                      color: color,
                      weight: FontWeight.w500,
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
    focus: true,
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
            'The language button switches between Gujarati and English.',
            'ભાષા બટન ગુજરાતી અને અંગ્રેજી વચ્ચે બદલે છે.',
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
        const SizedBox(height: 36),
        const PoweredBy(),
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
  const _BackButton({
    required this.scroll,
    this.buttonKey = const Key('back'),
    this.onTap,
    this.language = false,
    this.gujarati = false,
  });

  final ScrollController scroll;
  final Key buttonKey;

  /// Defaults to closing the page.
  final VoidCallback? onTap;

  /// Shows the language picture instead of the back arrow.
  final bool language;

  /// The language being read (for the language picture's swap).
  final bool gujarati;

  @override
  Widget build(BuildContext context) {
    final solid = Kiosk.light ? Kiosk.cream : Kiosk.sheet;
    final iconColor = Kiosk.light ? Kiosk.ink : Kiosk.cream;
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
              key: buttonKey,
              size: 100,
              onTap: onTap ?? () => Navigator.of(context).pop(),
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
              child: language
                  ? SwapLanguageIcon(
                      gujarati: gujarati,
                      size: 68,
                      color: Color.lerp(Kiosk.cream, iconColor, t),
                    )
                  : Icon(
                      Icons.arrow_back_ios_new,
                      size: 40,
                      color: Color.lerp(Kiosk.cream, iconColor, t),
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

/// On a wide (desktop) window the sheet opens almost full height and fully
/// solid, so the details are easy to read.
const _wideCanvas = 1300.0;
const _sheetStartWide = 0.92;

/// Opens the bird's details as a glass sheet that slides up from the bottom
/// over whatever is on screen. Dragging it up makes it full screen; back (or
/// dragging it down) closes it and leaves the list exactly where it was.
void openBirdSheet(
  BuildContext context,
  Bird bird,
  KioskController controller,
) {
  final wide = MediaQuery.sizeOf(context).width > _wideCanvas;
  FocusScope.of(context).unfocus();
  Guide.instance.birdOpened();
  // Once the sheet is up, add the rest of the birds behind it.
  controller.loadRestSoon();
  final navigator = Navigator.of(context);
  final localizations = MaterialLocalizations.of(context);
  navigator
      .push(
        _BlurredSheetRoute<void>(
          // On a wide window the sheet is solid, so its blurs (the sheet and
          // every card in it) are switched off: they only slowed scrolling.
          builder: (_) {
            final sheet = BirdSheet(bird: bird, controller: controller);
            return wide ? NoBlur(child: sheet) : sheet;
          },
          blurBackdrop: !wide,
          capturedThemes: InheritedTheme.capture(
            from: context,
            to: navigator.context,
          ),
          barrierLabel: localizations.scrimLabel,
          barrierOnTapHint: localizations.scrimOnTapHint(
            localizations.bottomSheetLabel,
          ),
          isScrollControlled: true,
          constraints: BoxConstraints(
            maxWidth: min(MediaQuery.sizeOf(context).width, 1500),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          // A low-end phone cannot blur, so it dims more instead.
          modalBarrierColor: Colors.black.withValues(
            alpha: Kiosk.lite ? 0.6 : (wide ? 0.78 : 0.3),
          ),
        ),
      )
      .whenComplete(Guide.instance.birdClosed);
}

/// The bird sheet's route: the page behind it is blurred as the sheet comes
/// up, so the sheet is the focus and the text behind does not show through
/// and clash with it.
class _BlurredSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _BlurredSheetRoute({
    required super.builder,
    required super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.isScrollControlled = true,
    super.constraints,
    super.backgroundColor,
    super.elevation,
    super.modalBarrierColor,
    this.blurOnLite = false,
    this.blurBackdrop = true,
  });

  /// A heavy blur, on low-end phones too (the Help card).
  final bool blurOnLite;

  /// Blur the page behind the sheet. Off on wide windows (a plain dim instead).
  final bool blurBackdrop;

  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    if ((Kiosk.lite || !blurBackdrop) && !blurOnLite) return barrier;
    final strength = blurOnLite ? 40.0 : 14.0;
    return AnimatedBuilder(
      animation: animation!,
      builder: (context, child) {
        final sigma = strength * Curves.easeOut.transform(animation!.value);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        );
      },
      child: barrier,
    );
  }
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
  double _start = _sheetStart;
  bool _wide = false;
  bool _sized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sized) return;
    _sized = true;
    _wide = MediaQuery.sizeOf(context).width > _wideCanvas;
    if (_wide) {
      _start = _sheetStartWide;
      _extent.value = _start;
    }
  }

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
        initialChildSize: _start,
        minChildSize: 0.3,
        maxChildSize: 1,
        snap: true,
        snapSizes: [_start],
        builder: (context, scroll) => ValueListenableBuilder<double>(
          valueListenable: _extent,
          // Near full screen, the corners square off and the content moves
          // down out of the status bar.
          builder: (context, extent, child) {
            final full = ((extent - 0.9) / 0.1).clamp(0.0, 1.0);
            // The glass turns solid as the sheet is pulled up, so the page
            // behind no longer shows through the top.
            // Mostly solid (a little see-through) at half height, so the page behind does not
            // show through; the frosted blur is kept.
            final solid = _wide
                ? 1.0
                : 0.75 +
                      0.25 *
                          ((extent - _sheetStart) / (0.94 - _sheetStart)).clamp(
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
                        // Language button, top right: shows the language you will
                        // switch to, like the one on the home screen.
                        Positioned(
                          right: 50,
                          top: 88 + pad.top * full,
                          child: ListenableBuilder(
                            listenable: widget.controller,
                            builder: (context, _) => _BackButton(
                              scroll: scroll,
                              buttonKey: const Key('sheet-language'),
                              language: true,
                              gujarati: widget.controller.gujarati,
                              onTap: () => widget.controller.setGujarati(
                                !widget.controller.gujarati,
                              ),
                            ),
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
    // A phone canvas is narrower, so the header is scaled down to fit.
    final narrow = MediaQuery.sizeOf(context).width < 1000;

    return [
      const SizedBox(height: 28),
      Center(child: sheetHandle()),
      // Room for the back button at the top left.
      const SizedBox(height: 225),
      // Name and call on the left, the bird on the right.
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 58),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
                    fontSize: 30,
                    height: 70,
                  ),
                  const SizedBox(height: 26),
                  Text(
                    bird.name.of(gu),
                    // No line limit: a limit clipped the bottom of long
                    // names. Line height leaves room for g, p, y and
                    // Gujarati marks.
                    style: Kiosk.serif(
                      narrow ? 58 : 76,
                      weight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    bird.scientificOf(gu),
                    style: Kiosk.sans(
                      38,
                      color: Kiosk.heroSubtitle,
                      style: FontStyle.italic,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _BirdCall(bird: bird, controller: c),
                ],
              ),
            ),
            const SizedBox(width: 20),
            SizedBox(
              width: narrow ? 290 : 440,
              height: narrow ? 264 : 400,
              child: Image.asset(
                bird.photo,
                fit: BoxFit.contain,
                cacheWidth: 880,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 44),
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
                Text(
                  c.t('About', 'વિશે'),
                  style: Kiosk.serif(
                    67,
                    weight: FontWeight.w700,
                    style: FontStyle.italic,
                  ),
                ),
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
            const SizedBox(height: 48),
            // On the web the visitor is already on their own device, so a
            // download button replaces the kiosk's QR code.
            if (kIsWeb)
              _DownloadCard(bird: bird, controller: c)
            else
              _QrCard(bird: bird, controller: c),
            const SizedBox(height: 56),
            const PoweredBy(),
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
          child: Glass(
            tint: 0.1,
            padding: const EdgeInsets.fromLTRB(12, 12, 28, 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Kiosk.edge(0.35), width: 1.5),
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 44,
                    color: Kiosk.cream,
                  ),
                ),
                const SizedBox(width: 16),
                for (final h in _bars.take(6))
                  Container(
                    width: 5,
                    height: h * 0.6,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: Kiosk.cream.withValues(alpha: playing ? 1 : 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                const SizedBox(width: 14),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      playing
                          ? widget.controller.t('Playing…', 'વાગે છે…')
                          : widget.controller.t(
                              'Listen to its call',
                              'તેનો અવાજ સાંભળો',
                            ),
                      style: Kiosk.sans(28, color: Kiosk.cream),
                    ),
                  ),
                ),
              ],
            ),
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

    final narrow = MediaQuery.sizeOf(context).width < 1000;

    Widget fact(IconData icon, String title, String value) => _maybeExpanded(
      expand: !narrow,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                      32,
                      color: Kiosk.brandSubtitle,
                      weight: FontWeight.w800,
                      style: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // No line limit: a long country name must show in full.
                Text(
                  value,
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

    final facts = <Widget>[
      fact(
        Icons.calendar_month_outlined,
        c.t('Arrives', 'આવે છે'),
        bird.arrives.of(gu),
      ),
      fact(
        Icons.location_on_outlined,
        c.t('Comes From', 'ક્યાંથી આવે'),
        _comesFrom(bird, gu),
      ),
      fact(
        Icons.straighten,
        c.t('Distance', 'અંતર'),
        bird.distance.of(gu).split('(').first.trim(),
      ),
    ];
    return Glass(
      tint: 0.08,
      radius: 60,
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 34),
      child: narrow
          // On a phone the three facts are stacked, so none is squeezed.
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < facts.length; i++) ...[
                  if (i > 0)
                    Container(
                      height: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 22),
                      color: Kiosk.edge(0.18),
                    ),
                  facts[i],
                ],
              ],
            )
          : Row(
              // Headings line up even when one value runs to more lines.
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [facts[0], divider(), facts[1], divider(), facts[2]],
            ),
    );
  }
}

/// [Expanded] inside a row; plain in a column (where Expanded would stretch).
Widget _maybeExpanded({required bool expand, required Widget child}) =>
    expand ? Expanded(child: child) : child;

/// Where it starts, what it eats, how it is doing, size, seasons and habitat:
/// ten small cards in two columns.
/// The text of a details card. A value with line breaks (Ecological role) is
/// shown one line per topic, with the topic ("Role:", "Feeds on:" ...) in bold.
Widget _cellText(String value) {
  final base = Kiosk.sans(30, weight: FontWeight.w300, height: 1.3);
  if (!value.contains('\n')) return Text(value, style: base);
  final lines = value.split('\n');
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < lines.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
          child: Text.rich(_topicLine(lines[i], base)),
        ),
    ],
  );
}

TextSpan _topicLine(String line, TextStyle base) {
  final colon = line.indexOf(': ');
  if (colon < 0) return TextSpan(text: line, style: base);
  return TextSpan(
    style: base,
    children: [
      TextSpan(
        text: line.substring(0, colon + 1),
        style: base.copyWith(
          fontWeight: FontWeight.w800,
          color: Kiosk.brandSubtitle,
        ),
      ),
      TextSpan(text: line.substring(colon + 1)),
    ],
  );
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final gu = c.gujarati;

    // A null icon is the breeding card's nest, which Material has no icon for.
    Widget cell(IconData? icon, String title, String value) => Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 20, 22),
      decoration: BoxDecoration(
        color: Kiosk.cream.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Kiosk.edge(0.2), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Icon(icon, size: 44, color: Kiosk.cream)
          else
            CustomPaint(
              size: const Size.square(44),
              painter: _NestPainter(Kiosk.cream),
            ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Kiosk.sans(
                    31,
                    color: Kiosk.brandSubtitle,
                    weight: FontWeight.w800,
                    style: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 6),
                _cellText(value),
              ],
            ),
          ),
        ],
      ),
    );

    final items = <(IconData?, String, String)>[
      (
        Icons.flight_takeoff,
        c.t('Starts migrating', 'સ્થળાંતર શરૂ'),
        '${bird.startMonth.of(gu)} · ${bird.startLocation.of(gu)}',
      ),
      (
        Icons.restaurant_outlined,
        c.t('Eating habit', 'ખોરાક'),
        bird.dietText.of(gu),
      ),
      (
        Icons.shield_outlined,
        c.t('Extinction risk', 'લુપ્ત થવાનું જોખમ'),
        bird.conservationText.of(gu),
      ),
      (
        Icons.trending_up,
        c.t('Population trend', 'વસ્તીનું વલણ'),
        bird.trend.of(gu),
      ),
      (
        Icons.public,
        c.t('World population', 'વિશ્વની વસ્તી'),
        bird.population.of(gu),
      ),
      (Icons.straighten, c.t('Size', 'કદ'), bird.size.of(gu)),
      (Icons.monitor_weight_outlined, c.t('Weight', 'વજન'), bird.weight.of(gu)),
      (null, c.t('Breeding season', 'પ્રજનન ઋતુ'), bird.breeding.of(gu)),
      (
        Icons.favorite_border,
        c.t('Mating season', 'સમાગમ ઋતુ'),
        bird.mating.of(gu),
      ),
      (
        Icons.park_outlined,
        c.t('Preferred habitat', 'પસંદગીનું રહેઠાણ'),
        bird.habitat.of(gu),
      ),
      (Icons.air, c.t('Flying speed', 'ઉડવાની ઝડપ'), bird.flyingRange.of(gu)),
      (
        Icons.wb_twilight,
        c.t('Activity pattern', 'સક્રિય સમય'),
        bird.activity.of(gu),
      ),
      (
        Icons.set_meal_outlined,
        c.t('Hunting method', 'શિકારની રીત'),
        bird.foraging.of(gu),
      ),
      (
        Icons.groups_outlined,
        c.t('Social behavior', 'સામાજિક વર્તન'),
        bird.social.of(gu),
      ),
      (
        Icons.home_outlined,
        c.t('Nest and eggs', 'માળો અને ઈંડાં'),
        bird.nest.of(gu),
      ),
      (
        Icons.schedule,
        c.t('Best time to spot', 'જોવાનો શ્રેષ્ઠ સમય'),
        bird.bestTime.of(gu),
      ),
      (
        Icons.eco_outlined,
        c.t('Ecological role', 'પર્યાવરણીય ભૂમિકા'),
        bird.role.of(gu),
      ),
    ];

    return Glass(
      tint: 0.08,
      radius: 60,
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          // Why the bird uses Nal Sarovar: one full-width card on top.
          cell(
            Icons.water_outlined,
            c.t(
              'Likely reason for coming to Nal Sarovar',
              'નળ સરોવર આવવાનું સંભવિત કારણ',
            ),
            bird.reason.of(gu),
          ),
          const SizedBox(height: 20),
          // Two cards to a row; a last card on its own takes the full width.
          // A Table sizes each row from the cards' real layout, so the taller
          // card sets the height and no text can spill out of either one.
          for (var i = 0; i < items.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 20),
            if (i + 1 < items.length)
              Table(
                columnWidths: const {1: FixedColumnWidth(20)},
                defaultVerticalAlignment:
                    TableCellVerticalAlignment.intrinsicHeight,
                children: [
                  TableRow(
                    children: [
                      cell(items[i].$1, items[i].$2, items[i].$3),
                      const SizedBox.shrink(),
                      cell(items[i + 1].$1, items[i + 1].$2, items[i + 1].$3),
                    ],
                  ),
                ],
              )
            else
              cell(items[i].$1, items[i].$2, items[i].$3),
          ],
        ],
      ),
    );
  }
}

/// A QR code at the end of the page. Scanning it shows this bird's details as
/// plain text on the visitor's phone, so it works without internet.
class _QrCard extends StatelessWidget {
  const _QrCard({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  /// The text inside the code. With a PDF address set it is the link to this
  /// bird's PDF; otherwise the bird's details in the language being read.
  String _text() {
    if (pdfFileIds.isNotEmpty) return pdfUrl(bird.number);
    final g = controller.gujarati;
    final t = controller.t;
    if (qrAsPage) return _page(g, t);
    final lines = <String>[
      bird.name.of(g),
      bird.scientificOf(g),
      '${bird.status.label.of(g)} · ${bird.arrives.of(g)}',
      '${t('Size', 'કદ')}: ${bird.size.of(g)}',
      '${t('Weight', 'વજન')}: ${bird.weight.of(g)}',
      '${t('Food', 'ખોરાક')}: ${bird.dietText.of(g)}',
      '${t('Habitat', 'રહેઠાણ')}: ${bird.habitat.of(g)}',
      '${t('Breeding', 'પ્રજનન')}: ${bird.breeding.of(g)}',
      t('Nal Sarovar Bird Sanctuary', 'નળ સરોવર પક્ષી અભયારણ્ય'),
    ];
    var text = lines.join('\n');
    // Keep the code easy to scan: drop the longest lines if it grows too big.
    while (utf8.encode(text).length > 900 && lines.length > 5) {
      lines.removeAt(lines.length - 2);
      text = lines.join('\n');
    }
    return text;
  }

  /// A small web page as a data: address. Fields are added in order of
  /// importance while the code stays small enough for a phone to scan.
  String _page(bool g, String Function(String, String) t) {
    String esc(String s) => s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
    final fields = <(String, String)>[
      (t('About', 'વિશે'), bird.about.of(g)),
      (t('Size', 'કદ'), bird.size.of(g)),
      (t('Weight', 'વજન'), bird.weight.of(g)),
      (t('Food', 'ખોરાક'), bird.dietText.of(g)),
      (t('Habitat', 'રહેઠાણ'), bird.habitat.of(g)),
      (t('Breeding', 'પ્રજનન'), bird.breeding.of(g)),
      (t('Mating', 'સમાગમ'), bird.mating.of(g)),
      (t('Population', 'વસ્તી'), bird.population.of(g)),
    ];
    String build(List<(String, String)> use) {
      final b = StringBuffer(
        '<meta charset=utf-8><meta name=viewport content=width=device-width>'
        '<body style="font:20px sans-serif;margin:14px">'
        '<h2>${esc(bird.name.of(g))}</h2><i>${esc(bird.scientificOf(g))}</i>'
        '<p><b>${esc(bird.status.label.of(g))}</b> · ${esc(bird.arrives.of(g))}',
      );
      for (final f in use) {
        b.write('<p><b>${esc(f.$1)}</b><br>${esc(f.$2)}');
      }
      b.write(
        '<p><small>${t('Nal Sarovar Bird Sanctuary', 'નળ સરોવર પક્ષી અભયારણ્ય')}',
      );
      return 'data:text/html;charset=utf-8,${b.toString().replaceAll('%', '%25').replaceAll('#', '%23')}';
    }

    final use = <(String, String)>[];
    for (final f in fields) {
      final next = build([...use, f]);
      if (utf8.encode(next).length <= 650) use.add(f);
    }
    return build(use);
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final qr = QrImage(
      QrCode.fromData(data: _text(), errorCorrectLevel: QrErrorCorrectLevel.L),
    );
    return Glass(
      mint: true,
      tint: 0.1,
      radius: 56,
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 32),
      child: Row(
        children: [
          Container(
            width: 280,
            height: 280,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(24),
            ),
            child: CustomPaint(painter: _QrPainter(qr)),
          ),
          const SizedBox(width: 30),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.t(
                    'Scan to Download Bird Card',
                    'બર્ડ કાર્ડ ડાઉનલોડ કરવા સ્કૅન કરો',
                  ),
                  style: Kiosk.sans(40, weight: FontWeight.w700, height: 1.2),
                ),
                const SizedBox(height: 12),
                Text(
                  c.t(
                    'Save offline details & field guide to your mobile device',
                    'ઑફલાઇન માહિતી અને ફીલ્ડ ગાઇડ તમારા મોબાઇલમાં સાચવો',
                  ),
                  style: Kiosk.sans(
                    28,
                    color: Kiosk.heroSubtitle,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Kiosk.edge(0.4), width: 1.5),
            ),
            child: Icon(
              Icons.file_download_outlined,
              size: 48,
              color: Kiosk.cream,
            ),
          ),
        ],
      ),
    );
  }
}

/// Web version of the QR card: download this bird's PDF directly, or copy its
/// link to share.
class _DownloadCard extends StatefulWidget {
  const _DownloadCard({required this.bird, required this.controller});

  final Bird bird;
  final KioskController controller;

  @override
  State<_DownloadCard> createState() => _DownloadCardState();
}

class _DownloadCardState extends State<_DownloadCard> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: pdfUrl(widget.bird.number)));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  /// Opens the bird card (English, then Gujarati) ready to save as a PDF.
  void _download() {
    final bird = widget.bird;
    openHtmlPage(
      birdCardHtml(
        bird,
        assetBase: Uri.base.resolve('assets/').toString(),
        comesFromEn: _comesFrom(bird, false),
        comesFromGu: _comesFrom(bird, true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Glass(
      mint: true,
      tint: 0.1,
      radius: 56,
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Kiosk.edge(0.4), width: 1.5),
                ),
                child: Icon(
                  Icons.file_download_outlined,
                  size: 52,
                  color: Kiosk.cream,
                ),
              ),
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.t('Download Bird Card', 'બર્ડ કાર્ડ ડાઉનલોડ કરો'),
                      style: Kiosk.sans(
                        42,
                        weight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      c.t(
                        'Save offline details & field guide as a PDF',
                        'ઑફલાઇન માહિતી અને ફીલ્ડ ગાઇડ PDF તરીકે સાચવો',
                      ),
                      style: Kiosk.sans(
                        28,
                        color: Kiosk.heroSubtitle,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Full width, one under the other, so the labels always fit on a
          // phone.
          SizedBox(
            width: double.infinity,
            child: GlassPill(
              label: c.t('Download PDF', 'PDF ડાઉનલોડ'),
              icon: Icons.file_download_outlined,
              fontSize: 32,
              height: 90,
              highlighted: true,
              onTap: _download,
            ),
          ),
          if (pdfFileIds.containsKey(widget.bird.number)) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: GlassPill(
                label: _copied
                    ? c.t('Link copied', 'લિંક કૉપિ થઈ')
                    : c.t('Copy link', 'લિંક કૉપિ કરો'),
                icon: _copied ? Icons.check : Icons.link,
                fontSize: 32,
                height: 90,
                onTap: _copy,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.qr);

  final QrImage qr;

  @override
  void paint(Canvas canvas, Size size) {
    final n = qr.moduleCount;
    final cell = size.width / n;
    final paint = Paint()
      ..color = const Color(0xFF000000)
      ..isAntiAlias = false;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (qr.isDark(y, x)) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.6, cell + 0.6),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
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
