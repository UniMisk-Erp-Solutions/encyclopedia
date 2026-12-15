import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'bird_widgets.dart';
import 'guide.dart';
import 'idle.dart';
import 'kiosk_controller.dart';
import 'settings.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind the status bar and the navigation bar, like an iPhone app.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  runApp(const KioskApp());
}

/// Every screen is laid out on a canvas 1080 units wide. Its height follows
/// the real screen's shape, so the app fills the whole screen with no bars.
const _canvasWidth = 1080.0;

class KioskApp extends StatefulWidget {
  const KioskApp({super.key, this.idleTimeout = defaultIdleTimeout});

  /// How long with no touches before returning to the home page.
  final Duration idleTimeout;

  @override
  State<KioskApp> createState() => _KioskAppState();
}

class _KioskAppState extends State<KioskApp> {
  final _controller = KioskController();

  @override
  void dispose() {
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
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Kiosk.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B7A4A),
          brightness: Brightness.dark,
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
                    child!,
                    const Positioned.fill(child: GuideLayer()),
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

class _KioskShellState extends State<KioskShell> {
  KioskController get _controller => widget.controller;

  /// How far the home screen is scrolled; blurs the photo.
  final _homeScroll = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _controller.startStaging();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(Kiosk.photo), context);
  }

  @override
  void dispose() {
    _homeScroll.dispose();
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
          body: Stack(
            children: [
              Positioned.fill(child: _Backdrop(scroll: _homeScroll)),
              Positioned.fill(
                child: HomeTab(controller: c, scroll: _homeScroll),
              ),
            ],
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
        if (blur > 0.5) {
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
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00161A10),
                      Color(0xB3161A10),
                      Kiosk.background,
                    ],
                    stops: [0, 0.6, 1],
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
                      Colors.black.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            if (dim > 0)
              Positioned.fill(
                child: ColoredBox(color: Colors.black.withValues(alpha: dim)),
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
    required this.frostFrom,
  });

  final KioskController controller;
  final ValueListenable<double> scroll;

  /// Scroll offset at which the frosted background starts to appear.
  final double frostFrom;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final top = MediaQuery.paddingOf(context).top;
    final content = Padding(
      padding: EdgeInsets.fromLTRB(60, top + 28, 60, 28),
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
              child: const Icon(
                Icons.question_mark_rounded,
                size: 50,
                color: Kiosk.cream,
              ),
            ),
          ),
        ],
      ),
    );

    return ValueListenableBuilder<double>(
      valueListenable: scroll,
      builder: (context, offset, child) {
        final t = ((offset - frostFrom) / 160).clamp(0.0, 1.0);
        if (t == 0) return child!;
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30 * t, sigmaY: 30 * t),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Kiosk.background.withValues(alpha: 0.5 * t),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.12 * t),
                  ),
                ),
              ),
              child: child,
            ),
          ),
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
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 34, sigmaY: 34),
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF3A4530).withValues(alpha: 0.3),
                Kiosk.sheet.withValues(alpha: 0.52),
              ],
              stops: const [0, 0.45],
            ),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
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
    widget.controller.addListener(_onController);
  }

  int _seenResets = 0;
  DateTime _lastLoad = DateTime.fromMillisecondsSinceEpoch(0);

  /// After the idle reset, scroll back up to the hero.
  void _onController() {
    final resets = widget.controller.resets;
    if (resets == _seenResets) return;
    _seenResets = resets;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final height = MediaQuery.sizeOf(context).height;
    final heroHeight = max(height * 0.52, 1040.0);

    final heroText = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c.t('Discover', 'નળ સરોવરને'),
          style: Kiosk.display(104, color: const Color(0xFFE6DDCB)),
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
                minHeight: height - heroHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: sheetHandle()),
                    const SizedBox(height: 48),
                    BirdSection(controller: c),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: _Header(
            controller: c,
            scroll: widget.scroll,
            frostFrom: heroHeight - 420,
          ),
        ),
      ],
    );
  }
}
