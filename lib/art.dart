// Pictures drawn in code: the placeholder bird pictures, the logo and the
// binoculars tab icon. Bird pictures stand in until real photos are added
// (see Bird.photo in birds.dart).

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

// ---------------------------------------------------------------------------
// Bird pictures
// ---------------------------------------------------------------------------

/// Shape and colours of a painted bird. Positions and sizes are fractions of
/// the picture: x of the width, y of the height, sizes of the shorter side.
/// Every bird is described facing right; [facingLeft] mirrors it.
class BirdLook {
  const BirdLook({
    required this.scene,
    required this.body,
    required this.wing,
    required this.neck,
    required this.head,
    required this.bill,
    required this.legs,
    required this.bodyCenter,
    required this.bodyRadius,
    this.bodyTilt = 0,
    required this.neckStart,
    required this.neckCtrl1,
    required this.neckCtrl2,
    required this.headCenter,
    required this.headRadius,
    required this.neckWidth,
    required this.billLength,
    required this.billAngle,
    this.billWidth = 0.02,
    this.legTop = 0,
    this.legBottom = 0,
    this.legWidth = 0.011,
    this.tailLength = 0.04,
    this.swims = false,
    this.facingLeft = false,
  });

  /// Main colour of the background (marsh and water).
  final Color scene;
  final Color body, wing, neck, head, bill, legs;
  final Offset bodyCenter;
  final Size bodyRadius;
  final double bodyTilt;
  final Offset neckStart, neckCtrl1, neckCtrl2, headCenter;
  final double headRadius, neckWidth;

  /// Bill direction in radians: 0 points right, pi/2 points down.
  final double billLength, billAngle, billWidth;
  final double legTop, legBottom, legWidth;
  final double tailLength;

  /// Swimming birds sit in water and show no legs.
  final bool swims;
  final bool facingLeft;
}

/// The picture on a bird card or bird page: the photo if there is one,
/// otherwise the painted bird.
/// A bird (a cut-out picture with a transparent background) on a soft green
/// glow that matches the cards. The whole bird always shows, never cropped: it is fitted
/// inside the box, and [width] and [height] are the share of the box it may
/// fill. [lift] moves it up (-1) or down (1) inside the box. With [fade] the
/// scene melts into what is above and below it (used on the bird page).
/// [cacheWidth] decodes the pictures no larger than shown, which keeps memory
/// low with 60 birds.
class BirdPicture extends StatelessWidget {
  const BirdPicture({
    super.key,
    required this.photo,
    this.cacheWidth,
    this.width = 0.86,
    this.height = 0.7,
    this.lift = -0.3,
    this.fade = false,
  });

  final String photo;
  final int? cacheWidth;
  final double width;
  final double height;
  final double lift;
  final bool fade;

  @override
  Widget build(BuildContext context) {
    // A soft green glow on the same dark green as the glass cards, so the
    // bird blends in with no visible edge.
    // On the bird page in the light theme the glow is ivory instead.
    final bright = Kiosk.light;
    Widget scene = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 0.95,
          colors: bright
              ? const [Color(0xFFFFFFFF), Color(0xFFE3EBD9), Color(0xFFD3DEC8)]
              : const [Color(0xFF4B5A3A), Color(0xFF2E3624), Color(0xFF1E2216)],
          stops: const [0, 0.55, 1],
        ),
      ),
    );
    if (fade) {
      scene = ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Color(0x99000000),
            Colors.black,
            Colors.black,
            Color(0x66000000),
            Colors.transparent,
          ],
          stops: [0, 0.12, 0.26, 0.52, 0.8, 1],
        ).createShader(rect),
        blendMode: BlendMode.dstIn,
        child: scene,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        scene,
        Align(
          alignment: Alignment(0, lift),
          child: FractionallySizedBox(
            widthFactor: width,
            heightFactor: height,
            child: Image.asset(
              photo,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              cacheWidth: cacheWidth,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class BirdPainter extends CustomPainter {
  const BirdPainter(this.look);

  final BirdLook look;

  @override
  void paint(Canvas canvas, Size size) {
    _paintScene(canvas, size);
    canvas.save();
    if (look.facingLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    _paintBird(canvas, size);
    canvas.restore();
    if (look.swims) _paintWater(canvas, size);
  }

  void _paintScene(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sky = Color.lerp(look.scene, const Color(0xFF1C2016), 0.55)!;
    final haze = Color.lerp(look.scene, const Color(0xFFE6D7B8), 0.18)!;
    final water = Color.lerp(look.scene, const Color(0xFF3A4A42), 0.45)!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sky, haze, look.scene, water],
          stops: const [0, 0.36, 0.42, 1],
        ).createShader(rect),
    );

    // A soft band of distant grass along the horizon.
    final random = Random(look.scene.toARGB32());
    final grass = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 160; i++) {
      final x = random.nextDouble() * size.width;
      final base = size.height * (0.40 + random.nextDouble() * 0.06);
      final height = size.height * (0.05 + random.nextDouble() * 0.12);
      grass
        ..strokeWidth = 1.5 + random.nextDouble() * 2.5
        ..color = Color.lerp(
          look.scene,
          const Color(0xFF1E2414),
          0.45 + random.nextDouble() * 0.4,
        )!.withValues(alpha: 0.85);
      final lean = (random.nextDouble() - 0.5) * height * 0.5;
      canvas.drawPath(
        Path()
          ..moveTo(x, base)
          ..quadraticBezierTo(x, base - height * 0.6, x + lean, base - height),
        grass,
      );
    }

    // Light ripples on the water.
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 2;
    for (var i = 0; i < 26; i++) {
      final y = size.height * (0.5 + random.nextDouble() * 0.5);
      final x = random.nextDouble() * size.width;
      final w = size.width * (0.05 + random.nextDouble() * 0.15);
      canvas.drawLine(Offset(x, y), Offset(x + w, y), ripple);
    }
  }

  void _paintBird(Canvas canvas, Size size) {
    final w = size.width, h = size.height, s = min(w, h);
    Offset p(Offset o) => Offset(o.dx * w, o.dy * h);
    final center = p(look.bodyCenter);
    final rx = look.bodyRadius.width * s, ry = look.bodyRadius.height * s;
    final headCenter = p(look.headCenter);
    // +1 when the head is right of the body, -1 when it is left.
    final dir = headCenter.dx >= center.dx ? 1.0 : -1.0;

    // Legs, with a slight backward knee, and ripples where the feet are.
    if (!look.swims && look.legBottom > 0) {
      final legs = Paint()
        ..color = look.legs
        ..strokeWidth = look.legWidth * s
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final top = look.legTop * h, bottom = look.legBottom * h;
      for (final offset in [-0.12, 0.06]) {
        final x = center.dx + offset * rx * 2 * dir;
        final knee = Offset(x - 0.02 * s * dir, top + (bottom - top) * 0.45);
        canvas.drawPath(
          Path()
            ..moveTo(x, top)
            ..lineTo(knee.dx, knee.dy)
            ..lineTo(x + 0.01 * s * dir, bottom),
          legs,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, bottom),
            width: s * 0.09,
            height: s * 0.018,
          ),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.18)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }

    // Body, tail and wing, drawn in the body's own tilted frame.
    canvas.save();
    canvas
      ..translate(center.dx, center.dy)
      ..rotate(look.bodyTilt);
    final bodyRect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    final tail = look.tailLength * s;
    canvas.drawPath(
      Path()
        ..moveTo(-dir * rx * 0.7, -ry * 0.6)
        ..lineTo(-dir * (rx + tail), -ry * 0.15 - tail * 0.2)
        ..lineTo(-dir * rx * 0.7, ry * 0.4)
        ..close(),
      Paint()..color = look.wing,
    );
    final bodyPath = Path()..addOval(bodyRect);
    canvas.drawPath(bodyPath, Paint()..color = look.body);
    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-dir * rx * 0.28, -ry * 0.25),
        width: rx * 1.5,
        height: ry * 1.35,
      ),
      Paint()..color = look.wing,
    );
    // A little shading under the belly.
    canvas.drawRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.18)],
        ).createShader(bodyRect),
    );
    canvas.restore();
    canvas.restore();

    // Neck, head and bill.
    canvas.drawPath(
      Path()
        ..moveTo(p(look.neckStart).dx, p(look.neckStart).dy)
        ..cubicTo(
          p(look.neckCtrl1).dx,
          p(look.neckCtrl1).dy,
          p(look.neckCtrl2).dx,
          p(look.neckCtrl2).dy,
          headCenter.dx,
          headCenter.dy,
        ),
      Paint()
        ..color = look.neck
        ..strokeWidth = look.neckWidth * s
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    final headR = look.headRadius * s;
    final along = Offset(cos(look.billAngle), sin(look.billAngle));
    final across = Offset(-along.dy, along.dx);
    final base = headCenter + along * headR * 0.7;
    final tip = base + along * look.billLength * s;
    final half = look.billWidth * s / 2;
    canvas.drawPath(
      Path()
        ..moveTo((base + across * half).dx, (base + across * half).dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo((base - across * half).dx, (base - across * half).dy)
        ..close(),
      Paint()..color = look.bill,
    );
    canvas.drawCircle(headCenter, headR, Paint()..color = look.head);
    canvas.drawCircle(
      headCenter + along * headR * 0.35 - across * headR * 0.25,
      max(2, headR * 0.16),
      Paint()..color = const Color(0xFF151515),
    );
  }

  void _paintWater(Canvas canvas, Size size) {
    final line =
        look.bodyCenter.dy * size.height +
        look.bodyRadius.height * min(size.width, size.height) * 0.35;
    final water = Color.lerp(look.scene, const Color(0xFF34443C), 0.5)!;
    final rect = Rect.fromLTRB(0, line, size.width, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [water.withValues(alpha: 0.82), water],
        ).createShader(rect),
    );
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final cx = look.bodyCenter.dx * size.width;
    final rx = look.bodyRadius.width * min(size.width, size.height);
    for (var i = 0; i < 3; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, line + 6 + i * 12),
          width: rx * (2.3 + i * 0.5),
          height: 10 + i * 8,
        ),
        ripple..color = Colors.white.withValues(alpha: 0.2 - i * 0.05),
      );
    }
  }

  @override
  bool shouldRepaint(BirdPainter oldDelegate) => oldDelegate.look != look;
}

// ---------------------------------------------------------------------------
// Small line drawings
// ---------------------------------------------------------------------------

/// The line-art bird in the header.
class LogoBird extends StatelessWidget {
  const LogoBird({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * 0.8), painter: const _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Offset p(double x, double y) => Offset(x * w, y * h);
    final line = Paint()
      ..color = Kiosk.cream
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // Head.
    canvas.drawCircle(p(0.68, 0.26), w * 0.1, line);
    // Beak.
    canvas.drawPath(
      Path()
        ..moveTo(p(0.775, 0.22).dx, p(0.775, 0.22).dy)
        ..lineTo(p(0.93, 0.27).dx, p(0.93, 0.27).dy)
        ..lineTo(p(0.775, 0.31).dx, p(0.775, 0.31).dy),
      line,
    );
    // Back and tail.
    canvas.drawPath(
      Path()
        ..moveTo(p(0.59, 0.21).dx, p(0.59, 0.21).dy)
        ..cubicTo(w * 0.42, h * 0.22, w * 0.28, h * 0.45, w * 0.06, h * 0.78),
      line,
    );
    // Breast and belly.
    canvas.drawPath(
      Path()
        ..moveTo(p(0.62, 0.36).dx, p(0.62, 0.36).dy)
        ..cubicTo(w * 0.66, h * 0.55, w * 0.55, h * 0.72, w * 0.36, h * 0.74)
        ..lineTo(w * 0.06, h * 0.78),
      line,
    );
    // Wing.
    canvas.drawPath(
      Path()
        ..moveTo(p(0.52, 0.40).dx, p(0.52, 0.40).dy)
        ..cubicTo(w * 0.45, h * 0.55, w * 0.32, h * 0.62, w * 0.18, h * 0.66),
      line,
    );
    // Legs and the branch.
    canvas.drawLine(p(0.42, 0.74), p(0.40, 0.92), line);
    canvas.drawLine(p(0.50, 0.73), p(0.50, 0.92), line);
    canvas.drawLine(p(0.16, 0.93), p(0.86, 0.91), line);
    canvas.drawCircle(
      p(0.70, 0.24),
      w * 0.012,
      line..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

/// Binoculars for the Explore tab (Material Icons has none).
class BinocularsIcon extends StatelessWidget {
  const BinocularsIcon({
    super.key,
    required this.size,
    required this.color,
    this.filled = false,
  });

  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _BinocularsPainter(color, filled),
  );
}

class _BinocularsPainter extends CustomPainter {
  const _BinocularsPainter(this.color, this.filled);

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final paint = Paint()
      ..color = color
      ..strokeWidth = s * 0.075
      ..strokeJoin = StrokeJoin.round
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke;
    RRect barrel(double left) => RRect.fromLTRBR(
      left * s,
      0.28 * s,
      (left + 0.3) * s,
      0.66 * s,
      Radius.circular(s * 0.06),
    );
    for (final (left, lens) in [(0.08, 0.27), (0.62, 0.73)]) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          (left + 0.05) * s,
          0.12 * s,
          (left + 0.25) * s,
          0.28 * s,
          Radius.circular(s * 0.04),
        ),
        paint,
      );
      canvas.drawRRect(barrel(left), paint);
      canvas.drawCircle(Offset(lens * s, 0.70 * s), 0.19 * s, paint);
    }
    canvas.drawRect(
      Rect.fromLTRB(0.38 * s, 0.40 * s, 0.62 * s, 0.56 * s),
      paint,
    );
  }

  @override
  bool shouldRepaint(_BinocularsPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}
