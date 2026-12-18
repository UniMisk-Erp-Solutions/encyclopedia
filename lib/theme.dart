// Colours, fonts and the frosted-glass surfaces shared by every screen.
//
// Sizes are in canvas units: the canvas is always 1080 wide, so 1 design px on
// a 390-pt-wide phone mock-up is about 2.77 units here.

import 'dart:ui' show ImageFilter;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Frosted blur of what is behind a surface. Blurring is the most expensive
/// thing the app draws, so on a low-end phone ([Kiosk.lite]) it is skipped.
class Frosted extends StatelessWidget {
  const Frosted({super.key, required this.sigma, required this.child});

  final double sigma;
  final Widget child;

  @override
  Widget build(BuildContext context) => Kiosk.lite
      ? child
      : BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        );
}

abstract final class Kiosk {
  /// A low-end phone (about 4 GB of memory or less): no blur, smaller
  /// pictures and smaller batches. Set once at start from the device memory.
  static bool lite = false;

  /// The light theme (chosen in staff settings). Every colour below follows
  /// it, so screens only ever ask for "cream" (main text and icons), "ink"
  /// (text on a cream button) and so on.
  static bool light = false;

  static Color get background =>
      light ? const Color(0xFFF7F5EE) : const Color(0xFF161A10);
  static Color get sheet =>
      light ? const Color(0xFFF7F5EE) : const Color(0xFF1E2216);

  /// Main text and icons: cream on dark, deep olive on light.
  static Color get cream =>
      light ? const Color(0xFF1E261B) : const Color(0xFFF4F1EA);
  static Color get sage =>
      light ? const Color(0xFF5A6555) : const Color(0xFFB5B2A6);
  static Color get brandSubtitle =>
      light ? const Color(0xFF5A6555) : const Color(0xFFD6D2C4);
  static Color get heroSubtitle =>
      light ? const Color(0xFF384234) : const Color(0xFFE6E2D6);

  /// Dark green from the dark theme, used on borders in the light theme.
  static const greenEdge = Color(0x802E3624);

  /// The word "Discover" on the home page.
  static Color get discover =>
      light ? const Color(0xFFFFFFFF) : const Color(0xFFE6DDCB);

  static Color get heroTitle =>
      light ? const Color(0xFF1E261B) : const Color(0xFFE6DDCB);
  static Color get navInactive =>
      light ? const Color(0xFF6E7869) : const Color(0xFF9E9B8E);

  /// Text on a cream (filled) button.
  static Color get ink =>
      light ? const Color(0xFFF7F5EE) : const Color(0xFF1E2216);

  /// Tint of the big glass sheets.
  static Color get sheetTint =>
      light ? const Color(0xFFFFFFFF) : const Color(0xFF2E3624);

  /// Lines, dividers and soft fills on surfaces: white on dark, olive on light.
  static Color edge(double alpha) =>
      (light ? cream : Colors.white).withValues(alpha: alpha);

  /// Text over bird photos (always on a dark scrim, in both themes).
  static const onPhoto = Color(0xFFF4F1EA);
  static const onPhotoSub = Color(0xFFC8C5B8);

  static String get photo => light
      ? 'assets/images/nal_sarovar_light.jpg'
      : 'assets/images/nal_sarovar_sunset.jpg';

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
    Color? color,
    FontWeight weight = FontWeight.w500,
    double height = 1.2,
    FontStyle? style,
  }) => _font(
    'Lora',
    TextStyle(
      fontSize: size,
      color: color ?? cream,
      fontWeight: weight,
      fontStyle: style,
      height: height,
    ),
  );

  /// Playfair Display: the hero title.
  static TextStyle display(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w600,
    double height = 1.12,
  }) => _font(
    'Playfair Display',
    TextStyle(
      fontSize: size,
      color: color ?? cream,
      fontWeight: weight,
      height: height,
    ),
  );

  /// Inter: subtitles, labels, controls, scientific names, body text.
  static TextStyle sans(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
    double height = 1.25,
  }) => _font(
    'Inter',
    TextStyle(
      fontSize: size,
      color: color ?? cream,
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
    this.mint = false,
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

  /// Light green transparent tint in the light theme (buttons).
  final bool mint;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final base = dark
        ? Kiosk.background
        : (Kiosk.light && mint ? const Color(0xFFBFE0B0) : Colors.white);
    // On the light theme the glass is whiter, so it still shows on ivory.
    final lift = Kiosk.light && !dark;
    final strong = lift
        ? (mint ? tint * 1.6 + 0.12 : tint * 3.2 + 0.2).clamp(0.0, 0.9)
        : tint * 1.5;
    final weak = lift ? strong * 0.8 : tint * 0.6;
    // With no blur the surface is a little more solid so text stays clear.
    final solid = Kiosk.lite ? 1.35 : 1.0;
    return ClipRRect(
      borderRadius: shape,
      child: Frosted(
        sigma: blur,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                base.withValues(alpha: (strong * solid).clamp(0, 1)),
                base.withValues(alpha: (weak * solid).clamp(0, 1)),
              ],
            ),
            border: Border.all(
              color: Kiosk.light && mint
                  ? Kiosk.greenEdge
                  : Kiosk.edge(dark ? 0.14 : (Kiosk.light ? 0.16 : 0.28)),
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
      mint: true,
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
/// The language button's picture: an "A" and a Gujarati letter with two
/// arrows between them (assets/logos/language.png, a white shape that is
/// tinted to [color], so it follows the theme like the other icons).
class LanguageIcon extends StatelessWidget {
  const LanguageIcon({super.key, this.size = 64, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/logos/language.png',
    width: size,
    height: size,
    color: color ?? Kiosk.cream,
    colorBlendMode: BlendMode.srcIn,
    filterQuality: FilterQuality.high,
    cacheWidth: 192,
  );
}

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
    mint: true,
    onTap: onTap,
    tint: 0.14,
    child: SizedBox.square(
      dimension: size,
      child: Center(child: child),
    ),
  );
}
