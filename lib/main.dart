import 'dart:async';
import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'bird_widgets.dart';
import 'exit_dialog.dart';
import 'guide.dart';
import 'idle.dart';
import 'kiosk_controller.dart';
import 'loading_screen.dart';
import 'settings.dart';
import 'prefs.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The loading picture's first frame is read at the same time as the saved
  // settings, so the moving picture starts as early as possible.
  final warm = warmLoadingGif();
  // Open in the theme the app was closed in.
  Kiosk.light = await Prefs.loadLight();
  Kiosk.lite = await Prefs.isLowEnd();
  if (Kiosk.lite) {
    // Keep fewer decoded pictures in memory.
    PaintingBinding.instance.imageCache
      ..maximumSizeBytes = 40 << 20
      ..maximumSize = 60;
  }
  // Draw behind the status bar and the navigation bar, like an iPhone app.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // The loading picture is light in both themes, so the bars match it first.
  SystemChrome.setSystemUIOverlayStyle(_overlayStyle(true));
  await warm;
  runApp(const KioskApp());
}

/// Status and navigation bar icons: light on the dark theme, dark on light.
SystemUiOverlayStyle _overlayStyle(bool light) => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  statusBarBrightness: light ? Brightness.light : Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: light ? Brightness.dark : Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

/// Every screen is laid out on a canvas 1080 units wide. Its height follows
/// the real screen's shape, so the app fills the whole screen with no bars.
const _canvasWidth = 1080.0;

class KioskApp extends StatefulWidget {
  const KioskApp({
    super.key,
    this.idleTimeout = defaultIdleTimeout,
    this.showLoading = true,
  });

  /// How long with no touches before returning to the home page.
  final Duration idleTimeout;

  /// Whether the animated loading picture plays first (tests turn it off).
  final bool showLoading;

  @override
  State<KioskApp> createState() => _KioskAppState();
}

class _KioskAppState extends State<KioskApp> {
  final _controller = KioskController();
  bool _light = Kiosk.light;

  /// The loading picture is on top until it has played and faded away.
  late bool _loading = widget.showLoading;

  /// The home page is built a little after the loading picture starts, so
  /// its work does not make the first turn of the animation stutter.
  late bool _homeReady = !widget.showLoading;
  Timer? _homeTimer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onController);
    if (!_homeReady) {
      _homeTimer = Timer(loadingHomeDelay, () {
        if (mounted) setState(() => _homeReady = true);
      });
    }
  }

  /// A theme change repaints every screen, sheet and the settings that are
  /// open, so each element is rebuilt (some are const and would not change).
  void _onController() {
    if (_light == _controller.light) return;
    _light = _controller.light;
    SystemChrome.setSystemUIOverlayStyle(_overlayStyle(_light));
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void rebuild(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    });
  }

  void _loadingDone() {
    // Free the animation's frames from memory.
    loadingGif.evict();
    SystemChrome.setSystemUIOverlayStyle(_overlayStyle(_light));
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _homeTimer?.cancel();
    _controller.removeListener(_onController);
    _controller.dispose();
    super.dispose();
  }

  /// Back to the home page from wherever the visitor left the app: the tour
  /// and every sheet close, the keyboard hides, and search, filters and sort
  /// are cleared.
  void _goHome() {
    Guide.instance.end();
    FocusManager.instance.primaryFocus?.unfocus();
    Guide.instance.navigatorKey.currentState?.popUntil((r) => r.isFirst);
    _controller.resetToHome();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nal Sarovar Bird Sanctuary',
      debugShowCheckedModeBanner: false,
      navigatorKey: Guide.instance.navigatorKey,
      theme: ThemeData(
        brightness: _light ? Brightness.light : Brightness.dark,
        scaffoldBackgroundColor: Kiosk.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B7A4A),
          brightness: _light ? Brightness.light : Brightness.dark,
        ),
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        if (media.size.isEmpty) return child!;
        final scale = media.size.width / _canvasWidth;
        final canvas = Size(_canvasWidth, media.size.height / scale);
        return FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.fromSize(
            size: canvas,
            child: MediaQuery(
              data: media.copyWith(
                size: canvas,
                devicePixelRatio: media.devicePixelRatio * scale,
                padding: media.padding / scale,
                viewPadding: media.viewPadding / scale,
                viewInsets: media.viewInsets / scale,
              ),
              // The guided tour sits above every page and sheet. IdleReset
              // sees touches on all of them.
              child: IdleReset(
                timeout: widget.idleTimeout,
                activity: _controller,
                onIdle: _goHome,
                child: Stack(
                  children: [
                    _homeReady ? child! : const SizedBox.expand(),
                    const Positioned.fill(child: GuideLayer()),
                    if (_loading)
                      Positioned.fill(
                        child: LoadingScreen(onDone: _loadingDone),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      home: KioskShell(controller: _controller),
    );
  }
}

/// The fixed photo with the home screen scrolling over it.
class KioskShell extends StatefulWidget {
  const KioskShell({super.key, required this.controller});

  final KioskController controller;

  @override
  State<KioskShell> createState() => _KioskShellState();
}

class _KioskShellState extends State<KioskShell> with WidgetsBindingObserver {
  KioskController get _controller => widget.controller;

  /// How far the home screen is scrolled; blurs the photo.
  final _homeScroll = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _controller.startStaging();
    WidgetsBinding.instance.addObserver(this);
    // Tell Android that the app handles Back itself (the exit question and
    // closing sheets). Flutter sends this too, but if its message comes
    // before the app has fully started it is ignored and Back would close the
    // app at once, so it is repeated a moment later and on every return.
    WidgetsBinding.instance.addPostFrameCallback((_) => _claimBack());
    Future.delayed(const Duration(milliseconds: 1500), _claimBack);
  }

  void _claimBack() {
    if (mounted) SystemNavigator.setFrameworkHandlesBack(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _claimBack();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(AssetImage(Kiosk.photo), context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _homeScroll.dispose();
    super.dispose();
  }

  bool _asking = false;

  /// Back was pressed on the home page: ask before leaving the app.
  Future<void> _confirmExit(BuildContext context) async {
    if (_asking) return;
    _asking = true;
    final leave = await askToExit(context, _controller);
    _asking = false;
    if (leave) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final c = _controller;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmExit(context);
          },
          child: Scaffold(
            backgroundColor: Kiosk.background,
            body: Stack(
              children: [
                Positioned.fill(child: _Backdrop(scroll: _homeScroll)),
                Positioned.fill(
                  child: HomeTab(controller: c, scroll: _homeScroll),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The sunset photo pinned to the top of the screen. It never scrolls; it
/// blurs and dims as the bird list scrolls over it.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.scroll});

  final ValueListenable<double> scroll;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final photoHeight = max(height * 0.62, 1150.0);
    return ValueListenableBuilder<double>(
      valueListenable: scroll,
      builder: (context, offset, _) {
        // Blur grows in steps of 2, so the photo is re-blurred far less often
        // while scrolling (and not at all once it is fully blurred).
        final blur = ((offset / 22).clamp(0.0, 24.0) / 2).round() * 2.0;
        final dim = (offset / 900).clamp(0.0, 0.4);
        Widget photo = Image.asset(
          Kiosk.photo,
          fit: BoxFit.cover,
          alignment: const Alignment(0.25, -0.3),
          gaplessPlayback: true,
          // Decode no wider than the screen needs.
          cacheWidth: 1080,
        );
        if (blur > 0.5 && !Kiosk.lite) {
          photo = ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: blur,
              sigmaY: blur,
              tileMode: TileMode.clamp,
            ),
            child: photo,
          );
        }
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: photoHeight,
              child: RepaintBoundary(child: photo),
            ),
            // Fade the bottom of the photo into the page colour.
            Positioned(
              left: 0,
              right: 0,
              top: photoHeight * 0.55,
              height: photoHeight * 0.45 + 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Kiosk.background.withValues(alpha: 0),
                      Kiosk.background.withValues(alpha: 0.7),
                      Kiosk.background,
                    ],
                    stops: const [0, 0.6, 1],
                  ),
                ),
              ),
            ),
            // Keep the status bar readable.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 320,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      (Kiosk.light ? Colors.white : Colors.black).withValues(
                        alpha: Kiosk.light ? 0.3 : 0.4,
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            if (dim > 0)
              Positioned.fill(
                child: ColoredBox(
                  color: (Kiosk.light ? Kiosk.background : Colors.black)
                      .withValues(alpha: dim),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Logo, name, language and Help. Fixed at the top; it frosts over once the
/// list scrolls underneath it.
class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.scroll,
    required this.fadeEnd,
  });

  final KioskController controller;
  final ValueListenable<double> scroll;

  /// Scroll offset at which the bar has completely faded out.
  final double fadeEnd;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final top = MediaQuery.paddingOf(context).top;
    // Three small logos across the very top: Forest Department, Nal Sarovar
    // (dark ink in the light theme, white in the dark theme) and Ramsar.
    final logos = Padding(
      padding: EdgeInsets.fromLTRB(60, top + 24, 60, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/logos/forest_dept.png',
            height: 88,
            cacheHeight: 176,
          ),
          Image.asset(
            Kiosk.light
                ? 'assets/logos/nal_sarovar_dark.png'
                : 'assets/logos/nal_sarovar_white.png',
            height: 88,
            cacheHeight: 176,
          ),
          Image.asset('assets/logos/ramsar.png', height: 88, cacheHeight: 176),
        ],
      ),
    );
    final bar = Padding(
      padding: const EdgeInsets.fromLTRB(60, 22, 60, 28),
      child: Row(
        children: [
          // Hold for 2 seconds to open the staff settings.
          StaffHold(controller: c, child: const LogoBird(size: 110)),
          const SizedBox(width: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.t('Nal Sarovar', 'નળ સરોવર'),
                style: Kiosk.serif(50, weight: FontWeight.w400, height: 1.1),
              ),
              const SizedBox(height: 6),
              Text(
                c.t('Bird Sanctuary', 'પક્ષી અભયારણ્ય'),
                style: Kiosk.sans(33, color: Kiosk.brandSubtitle, height: 1.2),
              ),
            ],
          ),
          const Spacer(),
          // Shows the language you will switch to.
          guideTarget(
            GuideTarget.language,
            GlassCircle(
              key: const Key('language'),
              onTap: () => c.setGujarati(!c.gujarati),
              child: Text(
                c.gujarati ? 'EN' : 'ગુ',
                style: Kiosk.sans(38, weight: FontWeight.w600, height: 1),
              ),
            ),
          ),
          const SizedBox(width: 20),
          // Starts the guided tour.
          guideTarget(
            GuideTarget.help,
            GlassCircle(
              key: const Key('help'),
              onTap: () => Guide.instance.start(c),
              child: Icon(
                Icons.question_mark_rounded,
                size: 50,
                color: Kiosk.cream,
              ),
            ),
          ),
        ],
      ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [logos, bar],
    );

    // The bar fades away as the bird sheet slides up to it.
    return ValueListenableBuilder<double>(
      valueListenable: scroll,
      builder: (context, offset, child) {
        final opacity = ((fadeEnd - offset) / 200).clamp(0.0, 1.0);
        return IgnorePointer(
          ignoring: opacity < 0.2,
          child: Opacity(opacity: opacity, child: child),
        );
      },
      child: content,
    );
  }
}

/// A big frosted panel with rounded top corners.
class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child, required this.minHeight});

  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(72)),
      child: Frosted(
        sigma: 34,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                (Kiosk.light ? Colors.white : const Color(0xFF3A4530))
                    .withValues(alpha: Kiosk.light ? 0.5 : 0.3),
                Kiosk.sheet.withValues(
                  alpha: (Kiosk.light ? 0.62 : 0.52) + (Kiosk.lite ? 0.25 : 0),
                ),
              ],
              stops: const [0, 0.45],
            ),
            border: Border(
              top: BorderSide(
                color: Kiosk.light
                    ? Colors.white.withValues(alpha: 0.8)
                    : Kiosk.edge(0.22),
                width: Kiosk.light ? 2 : 1,
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            58,
            28,
            58,
            MediaQuery.paddingOf(context).bottom + 60,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Distance from the top of the sheet to the heading: padding, handle, gap.
const _barGap = 28 + 12 + 48.0;

/// The heading and search row. They sit on the sheet and scroll with it, but
/// once the sheet reaches the top of the screen they stay there, on an almost
/// solid bar, while the bird cards scroll underneath. It is drawn above the
/// scrolling list (one copy only) and the list keeps blank room for it.
class _PinnedBar extends StatelessWidget {
  const _PinnedBar({
    required this.controller,
    required this.scroll,
    required this.heroHeight,
    required this.topInset,
  });

  final KioskController controller;
  final ValueListenable<double> scroll;
  final double heroHeight;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final pad = topInset + 20;
    // The Positioned must be a direct child of the page Stack, so the
    // moving part is a Transform inside it.
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: ValueListenableBuilder<double>(
        valueListenable: scroll,
        builder: (context, offset, _) {
          // Where the bar would be if it simply scrolled with the sheet.
          final natural = heroHeight - offset + _barGap - pad;
          final top = max(0.0, natural);
          // 0 while it moves with the sheet, 1 once it is pinned.
          final t = (1 - natural / 120).clamp(0.0, 1.0);
          final solid = Kiosk.sheet.withValues(alpha: Kiosk.lite ? 0.98 : 0.92);
          // The language and Home buttons appear once the bar is pinned.
          final content = Padding(
            padding: EdgeInsets.fromLTRB(58, pad, 58, 24),
            child: BirdControls(
              controller: controller,
              pinned: ((t - 0.6) / 0.4).clamp(0.0, 1.0),
            ),
          );
          return Transform.translate(
            offset: Offset(0, top),
            child: Stack(
              children: [
                // The background takes no touches, so dragging on the bar still
                // scrolls the list.
                Positioned.fill(
                  child: IgnorePointer(
                    child: t == 0
                        ? const SizedBox()
                        : Frosted(
                            sigma: 30 * t,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: solid.withValues(alpha: solid.a * t),
                                border: Border(
                                  bottom: BorderSide(
                                    color: Kiosk.edge(0.14 * t),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                content,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The fixed photo with the hero text, and the bird sheet scrolling over it.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.controller, required this.scroll});

  final KioskController controller;
  final ValueNotifier<double> scroll;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.scroll.value = 0;
    _scrollController.addListener(() {
      final offset = max(0.0, _scrollController.offset);
      widget.scroll.value = offset;
      // The visitor has started scrolling, or is near the end of what is
      // built: add the next batch of birds (not more often than every 300 ms,
      // since the new height is only known after the next layout).
      final pos = _scrollController.position;
      final nearEnd = pos.maxScrollExtent - offset < 1800;
      final now = DateTime.now();
      if ((offset > 120 && widget.controller.stagedFirst) || nearEnd) {
        if (!widget.controller.restLoaded &&
            now.difference(_lastLoad) > const Duration(milliseconds: 300)) {
          _lastLoad = now;
          widget.controller.loadRest();
        }
      }
    });
    _seenResets = widget.controller.resets;
    _lastQuery = widget.controller.query;
    widget.controller.addListener(_onController);
    widget.controller.searchFocused.addListener(_onSearchFocused);
  }

  String _lastQuery = '';

  /// The scroll position where the Explore bar is pinned at the top.
  double _pinnedTarget = 0;

  /// Scrolls so the Explore bar sits at the top, above the keyboard, with the
  /// results under it. [onlyUp] never scrolls back down the list.
  void _scrollToSearch({required bool onlyUp}) {
    if (!mounted || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final target = _pinnedTarget.clamp(0.0, pos.maxScrollExtent);
    final gap = target - pos.pixels;
    if (gap.abs() < 4 || (onlyUp && gap < 0)) return;
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  /// The visitor touched the search box: once the keyboard is up, scroll the
  /// box to the top of the screen.
  void _onSearchFocused() {
    for (final ms in const [320, 700]) {
      Future.delayed(
        Duration(milliseconds: ms),
        () => _scrollToSearch(onlyUp: true),
      );
    }
  }

  int _seenResets = 0;
  DateTime _lastLoad = DateTime.fromMillisecondsSinceEpoch(0);

  /// After the idle reset, scroll back up to the hero.
  void _onController() {
    // New search text: show the first results under the Explore bar.
    final query = widget.controller.query;
    if (query != _lastQuery) {
      _lastQuery = query;
      if (query.trim().isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToSearch(onlyUp: false),
        );
      }
    }
    final resets = widget.controller.resets;
    if (resets == _seenResets) return;
    _seenResets = resets;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    widget.controller.searchFocused.removeListener(_onSearchFocused);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final height = MediaQuery.sizeOf(context).height;
    final heroHeight = max(height * 0.52, 1040.0);
    _pinnedTarget =
        heroHeight + _barGap - (MediaQuery.paddingOf(context).top + 20);

    final heroText = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c.t('Discover', 'નળ સરોવરને'),
          style: Kiosk.display(104, color: Kiosk.discover),
        ),
        Text(c.t('Nal Sarovar', 'જાણો'), style: Kiosk.display(104)),
        const SizedBox(height: 26),
        Text(
          c.t(
            'Explore the vibrant birdlife\nof Gujarat',
            'ગુજરાતના રંગબેરંગી\nપક્ષીજીવનને જાણો',
          ),
          style: Kiosk.sans(42, color: Kiosk.heroSubtitle, height: 1.4),
        ),
      ],
    );

    return _buildPage(c, height, heroHeight, heroText);
  }

  Widget _buildPage(
    KioskController c,
    double height,
    double heroHeight,
    Widget heroText,
  ) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: heroHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(60, 0, 60, 80),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    // The hero text fades as it scrolls away.
                    child: ValueListenableBuilder<double>(
                      valueListenable: widget.scroll,
                      builder: (context, offset, child) => Opacity(
                        opacity: (1 - offset / (heroHeight * 0.45)).clamp(
                          0.0,
                          1.0,
                        ),
                        child: child,
                      ),
                      child: heroText,
                    ),
                  ),
                ),
              ),
              _GlassSheet(
                // Always a screen tall (plus a little), whatever the keyboard does, so
                // the list can scroll until the Explore bar is at the top and
                // does not jump when the keyboard opens or closes.
                minHeight: height + 160,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: sheetHandle()),
                    // Room for the heading and search, which are drawn on
                    // top (see _PinnedBar) so they can stay at the top.
                    const SizedBox(height: 48 + controlsHeight + 40),
                    BirdGrid(controller: c),
                  ],
                ),
              ),
            ],
          ),
        ),
        _PinnedBar(
          controller: c,
          scroll: widget.scroll,
          heroHeight: heroHeight,
          topInset: MediaQuery.paddingOf(context).top,
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: _Header(
            controller: c,
            scroll: widget.scroll,
            fadeEnd: heroHeight - 250,
          ),
        ),
      ],
    );
  }
}
