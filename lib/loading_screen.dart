// The picture shown for the first moments after the app opens. The phone's own
// launch screen (android/app/src/main/res/drawable/launch_background.xml) shows
// the same picture, so the hand-over between them cannot be seen.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'loading_art.dart';

/// How long the picture stays.
const loadingShowFor = Duration(milliseconds: 2000);

/// The home page starts building behind the picture after this long.
const loadingHomeDelay = Duration(milliseconds: 300);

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
      child: const AbsorbPointer(
        child: SizedBox.expand(
          child: CustomPaint(painter: LoadingArtPainter()),
        ),
      ),
    );
  }
}
