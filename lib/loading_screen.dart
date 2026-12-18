// The animated picture shown for the first moments after the app opens.
// The phone's own launch screen (a still of the first frame, see
// android/app/src/main/res/drawable/launch_background.xml) is drawn exactly
// like this, so the hand-over from it to the moving picture cannot be seen.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// The moving picture: 16 frames, 1.6 seconds, repeating.
const loadingGif = AssetImage('assets/splash/loading.webp');

/// How long it stays: two full turns of the animation.
const loadingShowFor = Duration(milliseconds: 3200);

/// The home page starts building after one full turn of the animation, so the
/// first turn is smooth; it then has the second turn to get ready.
const loadingHomeDelay = Duration(milliseconds: 1600);

/// Reads the first frame before the app's first screen is drawn, so the
/// picture is there from the very first frame and does not blink in.
Future<void> warmLoadingGif() async {
  final ready = Completer<void>();
  final stream = loadingGif.resolve(ImageConfiguration.empty);
  void done() {
    if (!ready.isCompleted) ready.complete();
  }

  final listener = ImageStreamListener(
    (_, _) => done(),
    onError: (_, _) => done(),
  );
  stream.addListener(listener);
  await ready.future.timeout(const Duration(seconds: 2), onTimeout: () {});
  stream.removeListener(listener);
}

// The picture is laid out on a 1080 x 2400 sheet that is stretched to the
// screen, the same as the still launch picture, so both line up exactly.
const _sheetW = 1080.0;
const _sheetH = 2400.0;
const _gifH = _sheetW * 356 / 268;
const _fadeH = 160.0;

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.onDone});

  /// Called once the picture has faded away.
  final VoidCallback onDone;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(loadingShowFor, () async {
      await _fade.reverse();
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      // Absorbs touches so nothing underneath is pressed by accident.
      child: AbsorbPointer(
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: _sheetW,
            height: _sheetH,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFF5EAD0),
                          Color(0xFFFBF1D9),
                          Color(0xFFF6EBD1),
                        ],
                        stops: [0, 0.5, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: (_sheetH - _gifH) / 2,
                  width: _sheetW,
                  height: _gifH,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const Image(
                        image: loadingGif,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                      ),
                      // Softens the top and bottom edges into the background.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: _fadeH,
                        child: _edge(const Color(0xFFF7EDD4), true),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: _fadeH,
                        child: _edge(const Color(0xFFF8EDD4), false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _edge(Color color, bool top) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: top
            ? [color, color.withValues(alpha: 0)]
            : [color.withValues(alpha: 0), color],
      ),
    ),
  );
}
