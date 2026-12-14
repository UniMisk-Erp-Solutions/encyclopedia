# Feature: Kiosk home screen (first version)

> **Replaced** on 2026-12-14 by the dark redesign described in
> [home-screen-redesign.md](home-screen-redesign.md). The map described here now
> lives on the Map tab; the category buttons were replaced by the Filter sheet.
> This page is kept as history.

## Purpose

The first screen a visitor sees: a wetland map with a starting point, featured
birds, category buttons and a search bar, in English or Gujarati. The layout
follows a hand-drawn sketch for a 1080 × 1920 portrait screen.

## Files

| File | Change |
|---|---|
| `lib/main.dart` | Replaced the starter counter app with the kiosk app |
| `lib/birds.dart` | New: `Label`, `Category`, `Bird` and the list of 7 birds |
| `lib/wetland_map.dart` | New: `WetlandMap` drawing and reed animation |
| `test/widget_test.dart` | Replaced the counter test with a kiosk test |

## Technical details

- **Scaling:** `MaterialApp.builder` draws the app on a fixed 1080 × 1920 canvas
  inside a `FittedBox`. Other screen shapes get black bars.
- **State:** `_HomeScreenState` holds two values, `_gujarati` and `_category`.
  Changing either rebuilds the screen. Nothing is saved after the app closes.
- **Language:** bird and category text is stored as `Label(en, gu)`. Short screen
  text uses `_t(english, gujarati)`.
- **Map:** `_LandPainter` draws water, shore, islands and the boat route once.
  `_ReedPainter` repaints with a 5-second repeating animation, inside a
  `RepaintBoundary` so the land is not redrawn.
- **Bird list:** filtered by the selected category and scrollable.
- **Bird page:** opened with `Navigator.push`. "Back to map" closes it.

## Implementation steps

1. Added the bird data in `lib/birds.dart`.
2. Drew the map in `lib/wetland_map.dart`.
3. Built the header, bird cards, categories, search bar and bird page in
   `lib/main.dart`.
4. Rewrote the test.
5. Ran `flutter analyze` (no issues) and `flutter test` (passed).
6. Previewed the home screen in a browser in both languages.

## Limits

- The map is an illustration, not the real geography.
- Bird pictures are placeholder icons.
- The bird call button is disabled, and search only shows a message.
- Gujarati text and bird facts are drafts that need checking.
- A bird page keeps the language that was selected on the home screen; it has no
  language button of its own.
