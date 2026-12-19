// The guided tour started by the Help (?) button. It blurs the whole app
// except one highlighted element, makes that element glow with a slow, smooth pulse,
// and explains it in a glass card. Some steps wait for the visitor to try the
// real thing (open a bird, go back); the rest move on with Next.

import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'birds.dart' show Label;
import 'bird_widgets.dart' show openHelpSheet;
import 'kiosk_controller.dart';
import 'theme.dart';

/// Parts of the app the tour can point at.
enum GuideTarget {
  search,
  sort,
  filter,
  firstCard,
  birdList,
  sheet,
  sheetBack,
  language,
  help,
}

enum GuideHint { none, tap, swipeUp }

class GuideStep {
  const GuideStep({
    required this.title,
    required this.text,
    this.target,
    this.passThrough = false,
    this.action,
    this.hint = GuideHint.none,
    this.alignment = 0.4,
    this.fullHeight = false,
  });

  final Label title;
  final Label text;

  /// What to highlight; null shows the card in the middle of a blurred screen.
  final GuideTarget? target;

  /// Whether touches on the highlighted part reach the app.
  final bool passThrough;

  /// When set, the step waits for the visitor to do this instead of showing
  /// Next (e.g. "Tap the glowing card to continue.").
  final Label? action;

  final GuideHint hint;

  /// Where on screen to scroll the target to (0 top, 1 bottom).
  final double alignment;

  /// Highlight the whole target, even when it is tall.
  final bool fullHeight;
}

const guideSteps = <GuideStep>[
  GuideStep(
    title: Label('Welcome to Nal Sarovar', 'નળ સરોવરમાં આપનું સ્વાગત છે'),
    text: Label(
      'This short guide shows you how to explore the birds. Tap Next to '
          'begin.',
      'આ ટૂંકી માર્ગદર્શિકા પક્ષીઓ કેવી રીતે જોવા તે બતાવે છે. શરૂ કરવા '
          'આગળ ટૅપ કરો.',
    ),
  ),
  GuideStep(
    target: GuideTarget.search,
    title: Label('Search', 'શોધ'),
    text: Label(
      "Type a bird's name here to find it quickly.",
      'પક્ષી ઝડપથી શોધવા અહીં તેનું નામ લખો.',
    ),
    alignment: 0.35,
  ),
  GuideStep(
    target: GuideTarget.sort,
    title: Label('Sort', 'ક્રમ'),
    text: Label(
      'Tap to put the birds in A–Z or Z–A order.',
      'પક્ષીઓને A–Z અથવા Z–A ક્રમમાં ગોઠવો.',
    ),
    alignment: 0.35,
  ),
  GuideStep(
    target: GuideTarget.filter,
    title: Label('Filter', 'ફિલ્ટર'),
    text: Label(
      'Show only birds from a region, season, migration type, diet or extinction risk.',
      'પ્રદેશ, ઋતુ, સ્થળાંતર કે રહેઠાણ પ્રમાણે જ પક્ષીઓ બતાવો.',
    ),
    alignment: 0.35,
  ),
  GuideStep(
    target: GuideTarget.firstCard,
    title: Label('Open a bird', 'પક્ષી ખોલો'),
    text: Label(
      "Tap this card to open the bird's details.",
      'પક્ષીની વિગતો ખોલવા આ કાર્ડ પર ટૅપ કરો.',
    ),
    action: Label(
      'Tap the glowing card to continue.',
      'આગળ વધવા ચમકતા કાર્ડ પર ટૅપ કરો.',
    ),
    passThrough: true,
    hint: GuideHint.tap,
    alignment: 0.3,
  ),
  GuideStep(
    target: GuideTarget.sheet,
    title: Label('Read more', 'વધુ વાંચો'),
    text: Label(
      'Swipe the card up to see the whole bird page.',
      'પક્ષીનું આખું પાનું જોવા કાર્ડને ઉપર સ્વાઇપ કરો.',
    ),
    action: Label(
      'Swipe up anywhere on the card to continue.',
      'આગળ વધવા કાર્ડ પર ગમે ત્યાં ઉપર સ્વાઇપ કરો.',
    ),
    passThrough: true,
    hint: GuideHint.swipeUp,
    fullHeight: true,
  ),
  GuideStep(
    target: GuideTarget.sheetBack,
    title: Label('Go back', 'પાછા જાઓ'),
    text: Label(
      'Tap back to return to the list, right where you left it.',
      'જ્યાં હતા ત્યાં જ યાદીમાં પાછા જવા પાછળ ટૅપ કરો.',
    ),
    action: Label(
      'Tap the glowing back button to continue.',
      'આગળ વધવા ચમકતા પાછળ બટન પર ટૅપ કરો.',
    ),
    passThrough: true,
    hint: GuideHint.tap,
    alignment: 0,
  ),
  GuideStep(
    target: GuideTarget.birdList,
    title: Label('Scroll for more', 'વધુ માટે સ્ક્રોલ કરો'),
    text: Label(
      'There are more birds below. Swipe up to see them all.',
      'નીચે વધુ પક્ષીઓ છે. બધાં જોવા ઉપર સ્વાઇપ કરો.',
    ),
    passThrough: true,
    hint: GuideHint.swipeUp,
    alignment: 0.15,
  ),
  GuideStep(
    target: GuideTarget.language,
    title: Label('Language', 'ભાષા'),
    text: Label(
      'Switch between English and Gujarati.',
      'અંગ્રેજી અને ગુજરાતી વચ્ચે બદલો.',
    ),
    passThrough: true,
  ),
  GuideStep(
    target: GuideTarget.help,
    title: Label('Need help again?', 'ફરી મદદ જોઈએ?'),
    text: Label(
      'Tap ? any time to replay this guide.',
      'આ માર્ગદર્શિકા ફરી જોવા ગમે ત્યારે ? ટૅપ કરો.',
    ),
  ),
];

const _sheetTargets = {GuideTarget.sheet, GuideTarget.sheetBack};

/// Which step of the tour is showing. There is one guide for the whole app.
class Guide extends ChangeNotifier {
  Guide._();

  static final instance = Guide._();

  /// Lets the tour open sheets although it sits above the Navigator.
  final navigatorKey = GlobalKey<NavigatorState>();

  final _keys = {
    for (final t in GuideTarget.values)
      t: GlobalKey(debugLabel: 'guide-${t.name}'),
  };

  KioskController? _controller;
  int? _index;

  GlobalKey keyFor(GuideTarget target) => _keys[target]!;

  bool get active => _index != null;
  int get index => _index ?? 0;
  int get total => guideSteps.length;
  bool get isLast => _index == guideSteps.length - 1;
  GuideStep? get step => _index == null ? null : guideSteps[_index!];
  KioskController? get controller => _controller;

  void start(KioskController controller) {
    _controller = controller;
    controller.loadRest(); // the tour points at the whole list
    _go(0);
  }

  void end() {
    _index = null;
    notifyListeners();
  }

  /// [found] is false when the highlighted part is not on screen (e.g. no
  /// bird matches the filters); then steps that wait for an action are
  /// skipped.
  void next({bool found = true}) {
    final s = step;
    if (s == null) return;
    if (!found && (s.target == GuideTarget.firstCard || s.action != null)) {
      _go(_indexOf(GuideTarget.birdList));
    } else if (isLast) {
      end();
    } else {
      _go(index + 1);
    }
  }

  /// Called when a bird sheet opens.
  void birdOpened() {
    if (step?.target != GuideTarget.firstCard) return;
    // Wait for the sheet to slide in before pointing inside it.
    Future.delayed(const Duration(milliseconds: 450), () {
      if (step?.target == GuideTarget.firstCard) {
        _go(_indexOf(GuideTarget.sheet));
      }
    });
  }

  /// Called when the bird sheet has been swiped up to full screen.
  void sheetExpanded() {
    if (step?.target == GuideTarget.sheet) {
      // Move on after the frame, not while the sheet is still laying out.
      Future.microtask(() {
        if (step?.target == GuideTarget.sheet) _go(index + 1);
      });
    }
  }

  /// Called when a bird sheet closes.
  void birdClosed() {
    if (_sheetTargets.contains(step?.target)) {
      _go(_indexOf(GuideTarget.birdList));
    }
  }

  int _indexOf(GuideTarget t) => guideSteps.indexWhere((s) => s.target == t);

  void _go(int i) {
    _index = i;
    notifyListeners();
  }
}

/// Marks [child] as something the tour can highlight.
Widget guideTarget(GuideTarget target, Widget child) =>
    KeyedSubtree(key: Guide.instance.keyFor(target), child: child);

const _glow = Color(0xFFF6D9A6);

/// The tour, drawn above everything else (including bird sheets).
class GuideLayer extends StatefulWidget {
  const GuideLayer({super.key});

  @override
  State<GuideLayer> createState() => _GuideLayerState();
}

class _GuideLayerState extends State<GuideLayer>
    with SingleTickerProviderStateMixin {
  final _guide = Guide.instance;
  late final _beat = AnimationController(
    vsync: this,
    // One slow, smooth breath of the glow.
    duration: const Duration(milliseconds: 3200),
  );
  int? _shown;

  @override
  void initState() {
    super.initState();
    _guide.addListener(_changed);
    _changed();
  }

  @override
  void dispose() {
    _guide.removeListener(_changed);
    _beat.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    if (_guide.active) {
      if (!_beat.isAnimating) _beat.repeat();
    } else {
      _beat.stop();
    }
    final now = _guide.active ? _guide.index : null;
    if (now != _shown) {
      _shown = now;
      final target = _guide.step?.target;
      if (target != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
      }
    }
    setState(() {});
  }

  /// Scrolls the highlighted part into view.
  void _reveal() {
    final step = _guide.step;
    final context = step?.target == null
        ? null
        : _guide.keyFor(step!.target!).currentContext;
    if (context == null || !context.mounted) return;
    Scrollable.ensureVisible(
      context,
      alignment: step!.alignment,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  /// Where the highlighted part is, in this layer's coordinates.
  Rect? _targetRect(GuideStep step) {
    if (step.target == null) return null;
    final target = _guide.keyFor(step.target!).currentContext;
    final box = target?.findRenderObject();
    final layer = context.findRenderObject();
    if (box is! RenderBox || layer is! RenderBox) return null;
    if (!box.attached || !box.hasSize || !layer.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero, ancestor: layer);
    return topLeft & box.size;
  }

  @override
  Widget build(BuildContext context) {
    if (!_guide.active) return const SizedBox.shrink();
    final c = _guide.controller!;
    return Material(
      type: MaterialType.transparency,
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) => AnimatedBuilder(
          animation: _beat,
          builder: (context, _) => _frame(context, c),
        ),
      ),
    );
  }

  Widget _frame(BuildContext context, KioskController c) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final step = _guide.step!;
    final t = _beat.value;
    final pulse = _breathe(t);

    Rect? hole = _targetRect(step)?.inflate(14);
    if (hole != null) {
      final screen = Rect.fromLTRB(
        0,
        pad.top,
        size.width,
        size.height - pad.bottom,
      );
      if (!hole.overlaps(screen)) {
        hole = null;
      } else {
        hole = hole.intersect(screen);
        // Big areas (the bird list, the sheet picture) keep room for the card.
        final maxHeight = size.height * 0.45;
        if (!step.fullHeight && hole.height > maxHeight) {
          hole = Rect.fromLTWH(hole.left, hole.top, hole.width, maxHeight);
        }
      }
    }
    final found = hole != null;
    final shape = hole == null
        ? null
        : RRect.fromRectAndRadius(
            hole,
            Radius.circular(min(hole.shortestSide / 2, 64)),
          );

    // Card below the highlight, above it, or pinned to the bottom.
    const cardRoom = 540.0;
    final card = _card(step, c, found);
    Positioned placed;
    if (hole == null) {
      placed = Positioned(
        left: 48,
        right: 48,
        top: size.height * 0.34,
        child: card,
      );
    } else {
      final below = size.height - pad.bottom - hole.bottom;
      final above = hole.top - pad.top;
      if (below >= cardRoom && below >= above) {
        placed = Positioned(
          left: 48,
          right: 48,
          top: hole.bottom + 44,
          child: card,
        );
      } else if (above >= cardRoom) {
        placed = Positioned(
          left: 48,
          right: 48,
          bottom: size.height - hole.top + 44,
          child: card,
        );
      } else {
        placed = Positioned(
          left: 48,
          right: 48,
          bottom: pad.bottom + 40,
          child: card,
        );
      }
    }

    return Stack(
      children: [
        Positioned.fill(
          child: _HoleBlocker(
            hole: hole,
            passThrough: step.passThrough,
            child: ClipPath(
              clipper: _HoleClipper(shape),
              // A heavy blur, on low-end phones too: only the highlighted
              // part and the card are meant to be read.
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.55)),
              ),
            ),
          ),
        ),
        if (shape != null)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _GlowPainter(shape, pulse)),
            ),
          ),
        if (hole != null && step.hint == GuideHint.tap)
          Positioned(
            left: hole.center.dx - 30,
            top: hole.center.dy + 6,
            child: IgnorePointer(
              child: Transform.scale(
                scale: 1 - 0.05 * pulse,
                alignment: Alignment.topLeft,
                child: const Icon(
                  Icons.touch_app,
                  size: 120,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 24, color: Colors.black54)],
                ),
              ),
            ),
          ),
        if (hole != null && step.hint == GuideHint.swipeUp)
          Positioned(
            left: hole.center.dx - 70,
            top: hole.center.dy - 70 + 90 - 180 * Curves.easeInOut.transform(t),
            child: IgnorePointer(
              child: Opacity(
                opacity: sin(pi * t).clamp(0.0, 1.0),
                child: const Icon(
                  Icons.swipe_up,
                  size: 140,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 24, color: Colors.black54)],
                ),
              ),
            ),
          ),
        placed,
      ],
    );
  }

  Widget _card(GuideStep step, KioskController c, bool found) {
    final gu = c.gujarati;
    final waits = step.action != null && found;
    final last = _guide.isLast;
    final n = _guide.index + 1;
    final total = _guide.total;

    // A solid card: nothing behind it shows through.
    return Material(
      color: Kiosk.background,
      elevation: 16,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(56),
        side: BorderSide(color: Kiosk.edge(0.2), width: 1.5),
      ),
      child: _cardBody(
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  c.t('Step $n of $total', 'પગલું $n / $total'),
                  style: Kiosk.sans(30, color: Kiosk.sage),
                ),
                const Spacer(),
                if (!last)
                  TextButton(
                    key: const Key('guide-skip'),
                    onPressed: _guide.end,
                    style: TextButton.styleFrom(
                      foregroundColor: Kiosk.cream,
                      minimumSize: const Size(0, 80),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: Text(
                      c.t('Skip tour', 'માર્ગદર્શન છોડો'),
                      style: Kiosk.sans(32, weight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              step.title.of(gu),
              style: Kiosk.serif(62, weight: FontWeight.w500),
            ),
            const SizedBox(height: 14),
            Text(
              step.text.of(gu),
              style: Kiosk.sans(40, color: Kiosk.heroSubtitle, height: 1.4),
            ),
            if (waits) ...[
              const SizedBox(height: 26),
              Row(
                children: [
                  const Icon(Icons.touch_app, size: 44, color: _glow),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      step.action!.of(gu),
                      style: Kiosk.sans(
                        34,
                        color: _glow,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 34),
              Row(
                children: [
                  if (last)
                    GlassPill(
                      key: const Key('guide-all-tips'),
                      icon: Icons.menu_book_outlined,
                      label: c.t('All tips', 'બધી ટિપ્સ'),
                      height: 100,
                      onTap: () {
                        _guide.end();
                        final nav = _guide.navigatorKey.currentContext;
                        if (nav != null) openHelpSheet(nav, c);
                      },
                    ),
                  const Spacer(),
                  FilledButton(
                    key: Key(last ? 'guide-done' : 'guide-next'),
                    onPressed: () => _guide.next(found: found),
                    style: FilledButton.styleFrom(
                      backgroundColor: Kiosk.cream,
                      foregroundColor: Kiosk.ink,
                      minimumSize: const Size(240, 100),
                      padding: const EdgeInsets.symmetric(horizontal: 48),
                    ),
                    child: Text(
                      last ? c.t('Done', 'પૂર્ણ') : c.t('Next', 'આગળ'),
                      style: Kiosk.sans(
                        38,
                        color: Kiosk.ink,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cardBody(Widget child) =>
      Padding(padding: const EdgeInsets.fromLTRB(52, 36, 36, 44), child: child);
}

/// A slow, even rise and fall (0 to 1) with no sudden changes.
double _breathe(double t) => 0.5 - 0.5 * cos(2 * pi * t);

/// Blurs and darkens everything except the highlighted hole.
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper(this.hole);

  final RRect? hole;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (hole != null) path.addRRect(hole!);
    return path;
  }

  @override
  bool shouldReclip(_HoleClipper old) => old.hole != hole;
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.hole, this.pulse);

  final RRect hole;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      hole.inflate(6 + 4 * pulse),
      Paint()
        ..color = _glow.withValues(alpha: 0.4 + 0.3 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12 + 6 * pulse
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 18 + 8 * pulse),
    );
    canvas.drawRRect(
      hole,
      Paint()
        ..color = Kiosk.onPhoto.withValues(alpha: 0.75 + 0.15 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.hole != hole || old.pulse != pulse;
}

/// Swallows touches everywhere except inside the hole when [passThrough] is
/// set, so the visitor can only use the highlighted part.
class _HoleBlocker extends SingleChildRenderObjectWidget {
  const _HoleBlocker({
    required this.hole,
    required this.passThrough,
    super.child,
  });

  final Rect? hole;
  final bool passThrough;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHoleBlocker(hole, passThrough);

  @override
  void updateRenderObject(BuildContext context, _RenderHoleBlocker render) {
    render
      ..hole = hole
      ..passThrough = passThrough;
  }
}

class _RenderHoleBlocker extends RenderProxyBox {
  _RenderHoleBlocker(this.hole, this.passThrough);

  Rect? hole;
  bool passThrough;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (passThrough && hole != null && hole!.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}
