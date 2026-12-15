# Low-end (4 GB) mode

## Purpose
On a phone with about 4 GB of memory or less the app drops its most expensive graphics so it stays smooth.

## Technical details
- `MainActivity.kt` (channel `kiosk/prefs`, method `isLowEnd`) is true when Android reports a low-RAM device or total memory is under about 4.7 GB (a 4 GB phone reports 3.5–3.9 GB). `main()` sets `Kiosk.lite` from it.
- When `Kiosk.lite` is on:
  - No blur: `Frosted` (lib/theme.dart) replaces every `BackdropFilter` and skips it; the scrolling photo blur is skipped too. Glass surfaces and sheets are a little more solid so text stays readable.
  - Bird card pictures decode at 420 px instead of 600.
  - Cards load in batches of 6 instead of 12.
  - The decoded-picture cache is limited to 40 MB / 60 images.
- Phones with more memory look exactly as before.
