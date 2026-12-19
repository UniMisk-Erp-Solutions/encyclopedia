# Vector loading picture

## Purpose
The loading page uses `Nal_Sarovar_HD_Vector.svg` as a still picture instead of the animation, so it is sharp on any screen.

## How it works
- `lib/loading_art.dart`: `LoadingArtPainter` draws the SVG's glow and its single path directly. No SVG package is needed.
- `lib/loading_screen.dart`: shows it for 2 seconds, then fades; the home page starts building after 0.3 seconds.
- `launch_image.jpg` (the Android launch picture) was rendered from the same painter, so the hand-over is not visible.
- `assets/splash/loading.webp` and its pubspec entry were removed.

## Steps to change the picture
1. Replace the path and colours in `lib/loading_art.dart` with those of the new SVG (path commands M, L, C and Z only).
2. Render it to 1080 x 2400 and save it as `android/app/src/main/res/drawable-nodpi/launch_image.jpg`.
3. Build and install.

This replaces `animated-loading-screen.md`.
