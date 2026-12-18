// The illustrated wetland map with swaying reeds.
// It is a drawing, not a survey map: replace it with real geography later.

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class WetlandMap extends StatefulWidget {
  const WetlandMap({super.key, required this.youAreHere});

  final String youAreHere;

  @override
  State<WetlandMap> createState() => _WetlandMapState();
}

class _WetlandMapState extends State<WetlandMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wind = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void initState() {
    super.initState();
    // The swaying reeds redraw every frame, so a low-end phone keeps them still.
    if (!Kiosk.lite) _wind.repeat();
  }

  @override
  void dispose() {
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _LandPainter()),
            RepaintBoundary(child: CustomPaint(painter: _ReedPainter(_wind))),
            Positioned(
              left: box.maxWidth * 0.5 - 180,
              width: 360,
              bottom: box.maxHeight * 0.07,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Text(
                      widget.youAreHere,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.location_on,
                    size: 96,
                    color: Color(0xFFD84315),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Water, shore and islands. Drawn once.
class _LandPainter extends CustomPainter {
  const _LandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFB7DDD8),
    );

    final shore = Path()
      ..moveTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.25, h * 0.78, w * 0.5, h * 0.84)
      ..quadraticBezierTo(w * 0.75, h * 0.90, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(shore, Paint()..color = const Color(0xFFD9E7B8));

    void island(double x, double y, double width, double height) {
      final rect = Rect.fromCenter(
        center: Offset(w * x, h * y),
        width: w * width,
        height: h * height,
      );
      canvas.drawOval(
        rect.inflate(16),
        Paint()..color = const Color(0xFFA9D3B8),
      );
      canvas.drawOval(rect, Paint()..color = const Color(0xFFC5DFA5));
    }

    island(0.24, 0.20, 0.32, 0.14);
    island(0.72, 0.34, 0.40, 0.17);
    island(0.34, 0.56, 0.36, 0.15);
    island(0.82, 0.66, 0.22, 0.09);

    // Dotted boat route from the starting point to the islands.
    final route = Path()
      ..moveTo(w * 0.5, h * 0.82)
      ..quadraticBezierTo(w * 0.70, h * 0.62, w * 0.52, h * 0.45)
      ..quadraticBezierTo(w * 0.36, h * 0.30, w * 0.60, h * 0.18);
    final dot = Paint()..color = Colors.white;
    for (final metric in route.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 30) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 6, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_LandPainter oldDelegate) => false;
}

/// Clumps of reeds that sway with the wind.
class _ReedPainter extends CustomPainter {
  _ReedPainter(this.wind) : super(repaint: wind);

  final Animation<double> wind;

  static const _clumps = [
    Offset(0.06, 0.12),
    Offset(0.30, 0.22),
    Offset(0.90, 0.14),
    Offset(0.66, 0.36),
    Offset(0.82, 0.38),
    Offset(0.10, 0.46),
    Offset(0.28, 0.58),
    Offset(0.42, 0.60),
    Offset(0.84, 0.68),
    Offset(0.08, 0.90),
    Offset(0.19, 0.96),
    Offset(0.80, 0.93),
    Offset(0.93, 0.87),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final blade = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    for (var c = 0; c < _clumps.length; c++) {
      final base = Offset(
        _clumps[c].dx * size.width,
        _clumps[c].dy * size.height,
      );
      for (var i = -3; i <= 3; i++) {
        final sway = sin(wind.value * 2 * pi + c + i * 0.3) * 9;
        final height = 78.0 - i.abs() * 9;
        final root = base + Offset(i * 9.0, 0);
        final tip = root + Offset(i * 7.0 + sway, -height);
        blade.color = i.isEven
            ? const Color(0xFF5E8C4A)
            : const Color(0xFF7FA862);
        canvas.drawPath(
          Path()
            ..moveTo(root.dx, root.dy)
            ..quadraticBezierTo(
              root.dx,
              root.dy - height * 0.6,
              tip.dx,
              tip.dy,
            ),
          blade,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ReedPainter oldDelegate) => false;
}
