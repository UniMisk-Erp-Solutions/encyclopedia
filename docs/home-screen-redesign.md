# Feature: Dark home screen redesign with Sort and Filter

> **Partly replaced** on 2026-12-14 by
> [glass-ui-photo-hero.md](glass-ui-photo-hero.md): the painted sunset became a
> fixed photo, the app now fills the whole screen, fonts and sizes follow the
> font list, Search moved next to Sort and Filter, and a Help button took its
> place in the header. Sort, Filter, the bird data and the cards still work as
> described here.

## Purpose

Rebuild the kiosk's home screen to match the "Nal Sarovar Bird Sanctuary"
mock-up: an earthy, dark-mode look with a sunset hero, a rounded sheet of bird
cards and a bottom navigation bar. The mock-up's "View all" link is replaced by
two buttons:

- **Sort: A–Z** switches the cards between A–Z and Z–A.
- **Filter** opens a sheet to filter by Country / Origin, Season / Time of year,
  Migration status and Habitat.

![Home screen](images/home.png)

## What the visitor sees

| Area | Contents |
|---|---|
| Hero (top) | Painted sunset over the wetland with grass, sun reflection and three flying birds. Line-art logo with "Nal Sarovar / Bird Sanctuary", a language button (ગુ / EN) and a frosted search button. "Discover Nal Sarovar", subtitle and a cream accent line. |
| Bird sheet | Drag-handle pill, "Explore the Birds", bird count, Sort and Filter pills, 2-column grid of cards. The page scrolls; the hero scrolls away with it. |
| Bird card | Painted picture, "Migratory"/"Resident" badge, heart (favourite), name, italic scientific name, cream arrow button. Tapping the card or the arrow opens the bird page. |
| Bottom bar | Home, Explore (all birds without the hero), Map (the wetland map), More (language, about Nal Sarovar). |
| Filter sheet | Four groups of tick-able pills, "Clear all" and "Show N birds". |
| Bird page | Large picture, name, scientific name, fact pills (status, season, origin, habitat), description, disabled bird-call button, Back. |
| Search | Text box; matches English or Gujarati name or scientific name. |

![Filter sheet](images/filter-sheet.png)
![Bird page](images/bird-page.png)

## Files

| File | Change |
|---|---|
| `lib/main.dart` | Rewritten: app theme, canvas scaling, `KioskShell` with the bottom bar, `HomeTab`, `ExploreTab`, `MapTab`, `MoreTab`, `SearchScreen` |
| `lib/bird_widgets.dart` | New: `BirdSection`, `BirdCard`, `FilterSheet`, `BirdPage` |
| `lib/birds.dart` | Rewritten: `Status`, `Origin`, `Season`, `Habitat`, `BirdFilter`, `visibleBirds()`, 8 birds with scientific names. `Category` removed. |
| `lib/art.dart` | New: `SunsetPainter`, `BirdLook`/`BirdPainter`/`BirdPicture`, `LogoBird`, `BinocularsIcon` |
| `lib/theme.dart` | New: `Kiosk` colours and text styles, `Glass` and `GlassPill` |
| `lib/kiosk_controller.dart` | New: `KioskController` holds language, sort, filter, favourites and tab |
| `lib/wetland_map.dart` | Unchanged; now shown on the Map tab |
| `test/widget_test.dart` | Rewritten: filter logic tests and a full screen walk-through |
| `docs/images/*.png` | Rendered previews of the home, filter and bird screens |

## Technical details

- **Colours:** background `#161A10`, sheet `#1E2216` (top `#283020`), cream text
  `#F4F1EA`, sage secondary text `#B5B2A6`. All live in `Kiosk` in
  `lib/theme.dart`.
- **Fonts:** headings use Georgia, falling back to Noto Serif or the system
  serif (Android has no Georgia). Body text uses the platform sans-serif
  (Roboto on Android). Playfair Display / Inter are not bundled because the
  font files are not in the project; add them under `fonts:` in `pubspec.yaml`
  and change `Kiosk.serif` to use them.
- **Glass:** `Glass` is a `BackdropFilter` blur (sigma 14) with a 14 % white
  tint and a thin light border, clipped to a pill or rounded rectangle.
- **Scaling:** the app is still drawn on a fixed 1080 × 1920 canvas inside a
  `FittedBox`. The `MediaQuery` is now overridden to that size so bottom sheets
  and pages size themselves against the canvas, not the real window.
- **State:** one `KioskController` (`ChangeNotifier`) is created by
  `KioskShell`. Screens rebuild through `ListenableBuilder`. Nothing is saved
  when the app closes, including favourites.
- **Sorting:** `visibleBirds()` sorts by English name, then reverses for Z–A.
  Gujarati mode keeps the English order so the order does not jump when the
  language changes.
- **Filtering:** `BirdFilter.matches()`. Within one group any ticked value
  matches (OR); every group with a tick must match (AND). A bird whose season is
  "All year" counts as seen in every season, so ticking "Winter" also shows
  resident birds. Ticking "All year" shows only resident birds. The sheet edits
  a copy and only applies it on "Show N birds"; closing the sheet keeps the old
  filters. When filters are on, the Filter pill turns cream and shows the count.
  If nothing matches, the grid shows "No birds match these filters" and a Clear
  button.
- **Pictures:** there are no bird photos in the project, so each bird has a
  `BirdLook` (colours plus body, neck, head, bill, leg and tail geometry) that
  `BirdPainter` draws over a marsh background. `Bird.photo` is ready for real
  photos: when set, `BirdPicture` shows `Image.asset` and falls back to the
  painting if the file is missing. The sunset hero is also painted
  (`SunsetPainter`, a fixed random seed so it looks the same every time).
- **Icons:** Material Icons has no binoculars, so `BinocularsIcon` draws one
  (outline when inactive, filled when active).
- **Language:** the ગુ / EN button was added to the hero header (it is not in
  the mock-up) so visitors can switch without opening More.

## Implementation steps

1. Extended the bird data with scientific name, status, origins, seasons and
   habitats; added the filter model and the sort/filter function; added the
   Black-winged Stilt.
2. Added the theme, glass widgets and the painted art.
3. Built the shell with four tabs, the home hero and sheet, the bird card grid,
   the Filter sheet, the bird page and search.
4. Rewrote the tests.
5. Checked the layout by rendering each screen to a PNG in a scratch test (real
   Georgia, Roboto and Material Icons fonts loaded) and adjusted the hero so the
   title no longer crosses the horizon.
6. Ran `flutter analyze` (no issues) and `flutter test` (4 tests passed).

## Testing note: Flutter version

`pubspec.yaml` asks for Dart 3.14.3 (Flutter 3.50.3). The only Flutter on this
PC is in `C:\src\flutter` (Flutter 3.47.9, Dart 3.13.7), and the
`C:\Users\<you>\develop\flutter` install named in the README was not there. The
checks above ran on a scratch copy with the SDK line lowered to `^3.13.0` and
packages taken from the local cache. The project's own `pubspec.yaml` was not
changed. Reinstall Flutter 3.50.3, or point Path to it, to run the tools
directly in this folder.

## Limits and next steps

- Bird pictures and the hero are drawings, not photos.
- The Gujarati text, origins, seasons, habitats and the "About" paragraph are
  drafts for the sanctuary staff to check.
- Gujarati text in headings falls back to a system Gujarati font, so it does not
  match the serif.
- Favourites are forgotten when the app closes and there is no favourites list
  yet.
- Not yet run on a phone or the kiosk screen.
