// Colours, fonts and the frosted-glass surface shared by every screen.

import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

abstract final class Kiosk {
  static const background = Color(0xFF161A10);
  static const sheet = Color(0xFF1E2216);
  static const sheetTop = Color(0xFF283020);
  static const navBar = Color(0xFF1A1E13);
  static const cream = Color(0xFFF4F1EA);
  static const sage = Color(0xFFB5B2A6);
  static const ink = Color(0xFF1E2216);

  /// Serif for headings. Georgia ships with Windows and macOS; Android and
  /// Linux fall back to their own serif (Noto Serif on Android). Bundle
  /// Playfair Display or Lora under fonts: in pubspec.yaml to use them.
  static const serif = 'Georgia';
  static const serifFallback = ['Noto Serif', 'serif'];

  static TextStyle heading(double size, {Color color = cream}) => TextStyle(
    fontFamily: serif,
    fontFamilyFallback: serifFallback,
    fontSize: size,
    color: color,
    height: 1.1,
  );

  static TextStyle body(
    double size, {
    Color color = cream,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
  }) => TextStyle(
    fontSize: size,
    color: color,
    fontWeight: weight,
    fontStyle: style,
    height: 1.25,
  );
}

/// A frosted, see-through surface with a thin light border.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 999,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.tint = 0.14,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double tint;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.white.withValues(alpha: tint),
          shape: RoundedRectangleBorder(
            borderRadius: shape,
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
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
    this.fontSize = 26,
    this.height = 64,
    this.highlighted = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double fontSize;
  final double height;

  /// Shown in cream when, for example, filters are active.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? Kiosk.ink : Kiosk.cream;
    return Glass(
      onTap: onTap,
      tint: highlighted ? 0.9 : 0.14,
      padding: EdgeInsets.symmetric(horizontal: height * 0.4),
      child: SizedBox(
        height: height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: fontSize * 1.2, color: color),
              SizedBox(width: fontSize * 0.4),
            ],
            Text(label, style: Kiosk.body(fontSize, color: color)),
          ],
        ),
      ),
    );
  }
}
