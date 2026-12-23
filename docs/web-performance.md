# Web performance (Flutter web)

A performance brief written for a React app was applied to this Flutter web app. Most of it was already in the app; this lists what exists and what was added.

**Already in the app (unchanged)**
- Low graphics mode (`Kiosk.lite`): no blur (`Frosted`), more opaque panels, smaller card pictures (420 px instead of 600 px), smaller batches (6 instead of 12), smaller image cache.
- Staged list: first 2 rows build first; the rest after 3 s, on scroll, search or when a bird opens (about 0.7 s after the sheet opens). Search and filter show all matches at once.
- Bird sheet is built only when a bird is opened; the loading picture is removed when it finishes; picture decoding is sized to the display (`cacheWidth`).
- Release build only (`flutter build web --release`); tree-shaken icons.

**Added**
- `lib/device_hint*.dart` + `lib/prefs.dart`: low graphics now starts from the first frame on a weak browser (4 GB of memory or less, or 2 CPU cores or fewer). Address overrides: `?lite=1` or `?graphics=low` force low; `?lite=0` or `?graphics=high` force full graphics.
- `lib/perf_guard.dart` (earlier): switches to low graphics while running if 4 in 10 frames take over 40 ms.
- `web/index.html`: an inline launch picture (cream page with "Nal Sarovar / BIRD SANCTUARY") shows before any app code loads and fades out on the first app frame; the hero photo is preloaded.

**Bundled fonts**
- `assets/fonts/` holds Lora (+ italic), Playfair Display, Inter (+ italic) and Noto Sans Gujarati (variable fonts, SIL Open Font License, from github.com/google/fonts; see `LICENSE.md` there). About 3.1 MB in total; the browser loads each only when text needs it.
- `lib/theme.dart` `_font` now uses them with the weight set on the `wght` axis, and Noto Sans Gujarati as the fallback, so Gujarati text no longer fetches a font from the internet. `Kiosk.useGoogleFonts` is false by default (set true to use the Google Fonts package again; the package stays in `pubspec.yaml`).
- Checked in the browser: all font requests are local, none go to Google, English and Gujarati render correctly.

**Not done / not measured**
- Not measured on a real low-end Android device, so no Lighthouse, DevTools or frame numbers yet.
- `main.dart.js` is about 5.9 MB and CanvasKit about 7 MB uncompressed; the host must serve them with gzip or brotli (Python's test server does not).
- React items (React.lazy, memo, virtualisation, useDeferredValue) do not apply to Flutter.

**Lag fixes (second pass)**
- Bird card status badges ("Migratory", "Resident") no longer use a backdrop blur (`GlassPill(blur: 0)`; `Glass` skips the filter when `blur <= 0`). 60 cards had meant 60 blur layers, the most expensive thing on weak graphics hardware.
- The blurred side photo and the column's shadow on wide windows sit in their own cached layers (`RepaintBoundary` in `lib/main.dart`), so scrolling does not redo them every frame.
- `PerfGuard` reacts sooner: a frame over 26 ms counts as slow, it decides after 30 frames when a third are slow, and starts 3 s after launch.
- Measured here (a PC with a working GPU): median frame 16.7 ms (60 fps) while scrolling, with a few 60-80 ms hitches when the rest of the cards are added on the first scroll. The lag on the user's PC could not be reproduced, so the gain there is not measured.

**Bird sheet scrolling (third pass)**
- On wide windows the sheet is solid, so its blurs could not be seen but were still computed on every frame while scrolling: the sheet itself, about 15 info cards (each a `Glass` with a backdrop blur) and the blur on the page behind it.
- `NoBlur` (in `lib/theme.dart`) switches off every `Frosted` blur below it; `openBirdSheet` wraps the sheet in it on wide windows, and the route passes `blurBackdrop: false`, so the page behind is only dimmed (78%).
- Phones keep the blur as before. Not measured: the preview tab was throttled, so frame times for this change could not be recorded; the user's PC was not available.
