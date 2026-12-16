# Animated loading screen

## Purpose
When the app opens, the "Nal Sarovar Bird Sanctuary" flamingo ripple animation (a GIF, 16 frames, 1.6 seconds per turn) plays full screen instead of a black or still screen, then fades into the home page.

## How it works
- **Still first frame (phone's own launch screen).** Android cannot play a GIF there, so `android/app/src/main/res/drawable-nodpi/launch_image.jpg` (1080 x 2400, used by `drawable/launch_background.xml` and `drawable-v21/`) is the GIF's first frame, drawn on a cream gradient with its top and bottom edges softened into the background.
- **Moving picture (Flutter).** `lib/loading_screen.dart` draws the same layout (a 1080 x 2400 sheet stretched to the screen, the GIF full width and centred, the same gradient and edge fades) with `assets/splash/loading.gif`, so the change from the still to the moving picture cannot be seen. `warmLoadingGif()` reads the first frame before the first screen is drawn so it does not blink in.
- **Timing.** It plays for 3.2 seconds (two full turns, `loadingShowFor`), then fades out over 0.6 seconds and is removed. The home page is already loading underneath, so it is ready when the picture goes. While it shows, touches are absorbed so nothing underneath is pressed.
- **Wiring.** `KioskApp` in `lib/main.dart` shows `LoadingScreen` on top of everything (`_loading`) and sets the status-bar icon colour for the light picture, then back to the theme's own colour when it ends. `KioskApp(showLoading: false)` skips it; the widget tests use that.

## Notes
The GIF is small (268 x 356 px), so on a phone it is enlarged about four times and looks a little soft. A larger GIF with the same name in `assets/splash/` would be sharper. If its shape or length changes, change `_gifH` and `loadingShowFor` in `lib/loading_screen.dart` and rebuild the first-frame picture.

## Update: shorter still picture, smoother first turn
- The saved settings and the GIF's first frame are now read at the same time (`main()` in `lib/main.dart`), so the still picture is on screen for less time before the animation starts. The time the phone itself needs to start the app cannot be shortened.
- The home page is built 1.6 seconds after the animation starts (`loadingHomeDelay` in `lib/loading_screen.dart`), so building it does not make the first turn stutter. It has the second turn to get ready before the picture fades out.

## Update: release build
The animation looked still partly because the debug build starts and draws slowly. The app is now installed as a release build (see `docs/release-build-and-low-end-mode.md`). The GIF itself is subtle: only the logo's shimmer, the ripples and a soft glow move. The animation's frames are freed from memory when it ends.
