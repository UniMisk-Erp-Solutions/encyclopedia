# Remembered theme and automatic shuffle

## Purpose
- The app opens in the theme it was closed in.
- The bird list is shuffled for the next visitor every time the kiosk returns to the home page after 10 idle minutes; nobody sees it change while using the app, and no loading appears.
- Light theme: buttons and bird cards have a dark-green border (from the dark theme); the Migratory/Resident badge is at the top right of each card.

## Technical details
- `lib/prefs.dart` talks to a native channel `kiosk/prefs` in `MainActivity.kt` (Android SharedPreferences, no plugin). `main()` loads the theme before the first frame; `KioskController.setLight` saves it. Without the channel (tests) it silently falls back to dark.
- `KioskController.resetToHome` (run by the idle reset, which fires after 10 minutes with no touch, so it never runs while someone is using the app) sets a new `_shuffleSeed`. `visibleBirds(..., shuffleSeed:)` then returns a random order. Cards already built stay built, so the new order appears at once with no reload. The first tap on Sort from the shuffled order gives A–Z.
- A fresh start shows A–Z until the first idle reset.
- Borders: `Kiosk.greenEdge`, used by mint `Glass` buttons and `BirdCard` in the light theme.
