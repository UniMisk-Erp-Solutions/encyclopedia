// Colours, fonts and the frosted-glass surfaces shared by every screen.
//
// Sizes are in canvas units: the canvas is always 1080 wide, so 1 design px on
// a 390-pt-wide phone mock-up is about 2.77 units here.

import 'dart:ui' show ImageFilter;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Kiosk {
  static const background = Color(0xFF161A10);
  static const sheet = Color(0xFF1E2216);
  static const cream = Color(0xFFF4F1EA);
  static const sage = Color(0xFFB5B2A6);
  static const brandSubtitle = Color(0xFFD6D2C4);
  static const heroSubtitle = Color(0xFFE6E2D6);
  static const scientific = Color(0xFFC8C5B8);
  static const navInactive = Color(0xFF9E9B8E);
  static const ink = Color(0xFF1E2216);

  static const photo = 'assets/images/nal_sarovar_sunset.jpg';

  /// Fonts come from Google Fonts (Lora, Playfair Display, Inter). They are
  /// downloaded the first time the app runs with internet and then cached on
  /// the device. Tests turn this off so they never touch the network; the
  /// family names are then used as plain font families.
  static bool useGoogleFonts = true;

  static TextStyle _font(String family, TextStyle style) => useGoogleFonts
      ? GoogleFonts.getFont(family, textStyle: style)
      : style.copyWith(fontFamily: family);

  /// Lora: brand name, section headings, bird names.
  static TextStyle serif(
    double size, {
    Color color = cream,
    FontWeight weight = FontWeight.w500,
    double height = 1.2,
  }) => _font(
    'Lora',
    TextStyle(fontSize: size, color: color, fontWeight: weight, height: height),
  );

  /// Playfair Display: the hero title.
  static TextStyle display(
    double size, {
    Color color = cream,
    FontWeight weight = FontWeight.w600,
    double height = 1.12,
  }) => _font(
    'Playfair Display',
    TextStyle(fontSize: size, color: color, fontWeight: weight, height: height),
  );

  /// Inter: subtitles, labels, controls, scientific names, body text.
  static TextStyle sans(
    double size, {
    Color color = cream,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
    double height = 1.25,
  }) => _font(
    'Inter',
    TextStyle(
      fontSize: size,
      color: color,
      fontWeight: weight,
      fontStyle: style,
      height: height,
    ),
  );
}

/// A frosted, see-through surface: blurs what is behind it, with a soft light
/// sheen and a thin bright edge.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 999,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.tint = 0.12,
    this.dark = false,
    this.blur = 22,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// How strongly the glass is tinted (0 to 1).
  final double tint;

  /// Dark smoked glass instead of light frosted glass.
  final bool dark;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final base = dark ? Kiosk.background : Colors.white;
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                base.withValues(alpha: (tint * 1.5).clamp(0, 1)),
                base.withValues(alpha: tint * 0.6),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: dark ? 0.14 : 0.28),
              width: 1.5,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: shape,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A frosted pill with an optional icon, used for Sort, Filter and badges.
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.fontSize = 36,
    this.height = 92,
    this.highlighted = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double fontSize;
  final double height;

  /// Shown in solid cream when, for example, filters are active.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? Kiosk.ink : Kiosk.cream;
    return Glass(
      onTap: onTap,
      tint: highlighted ? 0.62 : 0.12,
      padding: EdgeInsets.symmetric(horizontal: height * 0.36),
      child: SizedBox(
        height: height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: fontSize * 1.15, color: color),
              SizedBox(width: fontSize * 0.35),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Kiosk.sans(
                  fontSize,
                  color: color,
                  weight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round frosted button holding an icon or a short label.
class GlassCircle extends StatelessWidget {
  const GlassCircle({
    super.key,
    required this.child,
    required this.onTap,
    this.size = 104,
  });

  final Widget child;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Glass(
    onTap: onTap,
    tint: 0.14,
    child: SizedBox.square(
      dimension: size,
      child: Center(child: child),
    ),
  );
}
