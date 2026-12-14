# Feature: Full-screen glass UI with a fixed sunset photo

> **Partly replaced** on 2026-12-14 by
> [bird-sheet-and-search-bar.md](bird-sheet-and-search-bar.md): the floating
> tab bar (and the Explore, Map and More tabs) was removed, the search bar now
> sits under the heading with Sort and Filter beside it, and the bird page
> became a sheet that slides up over the list. The photo, glass, fonts,
> full-screen scaling and Help still work as described here.

## Purpose

Second pass on the home screen, from the owner's feedback on 2026-12-14:

1. Use the whole screen (no black bars at the top and bottom).
2. Use the supplied sunset photo at the top, with the watermark at the bottom
   right removed.
3. Keep the photo still: as the list scrolls up, the photo blurs.
4. An iPhone-like look with frosted glass everywhere.
5. Use the given font list (Lora / Playfair Display / Inter) through Google
   Fonts.
6. Replace the header's search button with Help.
7. Put Search beside Sort and Filter, on the right.

| Home | Scrolled | Help |
|---|---|---|
| ![Home](images/glass-phone-home.png) | ![Scrolled](images/glass-phone-scrolled.png) | ![Help](images/glass-help.png) |

The first two are screenshots from the Galaxy A50; the Help image is a test
render with stand-in fonts.

## How each point was done

### 1. Whole screen

- `KioskApp.builder` no longer forces 1080 × 1920. The canvas is still 1080
  units wide, but its height is `1080 × screen height / screen width`, so the
  app fills any screen shape. On the Galaxy A50 it is about 1080 × 2340.
- The status bar, navigation bar and keyboard sizes (`padding`, `viewPadding`,
  `viewInsets`) are divided by the same scale so they line up with the canvas.
- `main()` turns on edge-to-edge mode with transparent system bars, so the
  photo shows behind the status bar. The header and tab bar sit inside the
  safe area.
- Layouts that assumed a height of 1920 now read the height from
  `MediaQuery`.

### 2. Photo and watermark

- Saved as `assets/images/nal_sarovar_sunset.jpg` (895 × 1120) and listed under
  `assets:` in `pubspec.yaml`.
- The sparkle watermark (about x 751–799, y 975–1024) was covered with ffmpeg by
  copying an 80 × 80 patch of nearby grass (95 px to the left) over it with a
  soft round edge. ffmpeg's `delogo` filter was tried first but left a
  visible smudge.
- The painted sunset (`SunsetPainter`) was removed from `lib/art.dart`.

### 3. Fixed photo that blurs on scroll

- `KioskShell` stacks three layers: `_Backdrop` (the photo), the open tab, and
  the floating tab bar.
- `_Backdrop` pins the photo to the top 62 % of the screen (at least 1150
  units), fades its bottom into the page colour and darkens the top for the
  status bar. It never scrolls.
- `HomeTab` reports its scroll offset into a `ValueNotifier<double>`. The photo
  is blurred by `offset / 22` (up to sigma 24) and dimmed by up to 40 %. On the
  Explore, Map and More tabs it stays blurred (sigma 28) and dimmed.
- The hero text fades out as it scrolls away.
- `_Header` (logo, language, Help) stays pinned. Once the sheet reaches it, it
  gains a frosted background and a hairline border, like an iOS large title
  collapsing.

### 4. Glass everywhere

- `Glass` in `lib/theme.dart` is a `BackdropFilter` blur with a diagonal white
  sheen gradient and a thin bright border. `dark: true` gives smoked glass.
- Used for: the bird sheet (`_GlassSheet`, blur 34), the header when scrolled,
  Sort / Filter / Search pills, card badges and hearts (`GlassPill`,
  `GlassCircle`), the floating tab bar (a rounded capsule whose active tab
  has its own lighter capsule), the Filter and Help sheets
  (`showGlassSheet`), the Explore, Map and More panels and the bird page.

### 5. Fonts

Text styles come from `Kiosk.serif` (Lora), `Kiosk.display` (Playfair Display)
and `Kiosk.sans` (Inter), using `GoogleFonts.getFont` from the `google_fonts`
package (6.3.3). Sizes are the font-list sizes × about 2.77, because the canvas
is 1080 wide and the list is for a 390-pt phone:

| Element | Font | Weight | List size | Canvas size | Colour |
|---|---|---|---|---|---|
| Brand name | Lora | 400 | 18 px | 50 | #F4F1EA |
| Brand subtitle | Inter | 400 | 12 px | 33 | #D6D2C4 |
| Hero title | Playfair Display | 600 | 36–40 px | 104 | #F4F1EA |
| Hero subtitle | Inter | 400 | 15 px | 42 | #E6E2D6 |
| Section heading | Lora | 500 | 22 px | 61 | #F4F1EA |
| Sort / Filter pills | Inter | 500 | 13 px | 36 | #F4F1EA |
| Status badges | Inter | 500 | 11 px | 30 | #F4F1EA |
| Bird common name | Lora | 600 | 16 px | 44 | #FFFFFF |
| Scientific name | Inter italic | 400 | 11 px | 30 | #C8C5B8 |
| Tab labels | Inter | 500 active / 400 | 11 px | 30 | #F4F1EA / #9E9B8E |

Google Fonts downloads each font the first time the app runs with internet and
caches it on the device. Before that, and if there is no internet, the
platform's default font is shown. Tests set `Kiosk.useGoogleFonts = false` so
they never use the network.

### 6. Help instead of search in the header

The header's right-hand button is now **?**. It opens a glass sheet,
`openHelpSheet`, with seven bilingual tips (cards, Sort, Filter, Search,
hearts, language, Map) and a note to ask the visitor-centre staff. The More tab
also has a Help button.

### 7. Search beside Sort and Filter

- Sort and Filter are on the left; a round glass Search button is on the right.
  They shrink to fit rather than overflow when the labels are long.
- Tapping Search swaps the row for a glass search box with a close (×) button.
  Results update as you type and still respect the filter and sort.
  Closing clears the search.
- The search text is kept in `KioskController` (`searching`, `query`,
  `openSearch`, `closeSearch`, `setQuery`), and `shownBirds` applies it.
- The separate search page was removed.

## Files

| File | Change |
|---|---|
| `lib/main.dart` | Edge-to-edge setup, full-screen canvas scaling, `_Backdrop`, `_Header`, `_GlassSheet`, floating `_NavBar`, glass Explore/Map/More, search page removed |
| `lib/bird_widgets.dart` | Inline search, new card sizes and fonts, `showGlassSheet`, glass Filter sheet, `openHelpSheet`, edge-to-edge bird page |
| `lib/theme.dart` | Google Fonts text styles, new colours, glass sheen, `GlassCircle` |
| `lib/kiosk_controller.dart` | Search state |
| `lib/art.dart` | Painted sunset removed |
| `pubspec.yaml` | `google_fonts: ^6.3.3`, `assets/images/` |
| `assets/images/nal_sarovar_sunset.jpg` | New: the cleaned photo |
| `test/widget_test.dart` | Fonts off in tests; checks for inline search, Help and the back button |

## Testing

- `flutter analyze`: no issues. `flutter test`: 4 tests pass. Both were run on
  the scratch copy described in
  [offline-phone-install.md](offline-phone-install.md), because Flutter 3.50.3
  is not installed here.
- Rendered previews at the phone's shape to check layout.
- Built offline and installed on the Galaxy A50 with `adb install -r`.
  Screenshots confirm the full-screen photo, the real Google Fonts, and the
  photo blurring when the list is swiped up.

## Limits and next steps

- The photo is 895 × 1120, so it is slightly soft when stretched to 1080 wide.
  A larger original would look sharper.
- Fonts need internet once. For an offline kiosk, put the font files in
  `assets/google_fonts/` (google_fonts then uses them without downloading).
- On the A50 the Android three-button bar stays black; full-screen
  (immersive) mode would hide it on the kiosk.
- Many live blurs are drawn at once. The A50 scrolls smoothly in a debug
  build, but check speed on the kiosk hardware with a release build.
- When the list is scrolled down, Sort, Filter and Search scroll away with it.
- `pubspec.lock` was not updated (the older local Flutter would have pinned
  older package versions). Run `flutter pub get` with Flutter 3.50.3 to add
  `google_fonts` and its packages to it.
