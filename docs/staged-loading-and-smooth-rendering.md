# Feature: Staged loading and smoother rendering

## Purpose

The whole app runs on the device (client side), on a kiosk tablet that may
not be fast. The home page should appear quickly and scroll smoothly, so the
app now builds only what the visitor needs first and adds the rest a moment
later.

## Staged loading of the bird cards

| Layout | Cards built first | Rest |
|---|---|---|
| 2 columns | 4 (two rows) | The other birds |
| 3 columns | 6 (two rows) | The other birds |

The number comes from `KioskController.firstCards` (= columns × 2).
`stagedBirds` returns only those birds until `loadRest()` is called.

**The rest are added (and fade in over 0.45 s) at whichever comes first:**

1. The visitor opens a bird. The rest are added 0.7 s later, once the
   sheet has finished sliding up, so they are built behind it and the
   animation stays smooth (`loadRestSoon()` in `openBirdSheet`).
2. The visitor scrolls the page more than 120 units (`HomeTab` scroll
   listener).
3. The visitor searches, filters or changes the sort order (all matches are
   shown at once, so nothing is hidden).
4. The guided tour starts (it points at the whole list).
5. 3 seconds pass with no touch (a fallback so the page is complete).

After the idle reset (10 minutes with no touches) the page goes back to the
first cards and the same staging starts again (`startStaging()`).

The bird sheet itself is built only when a bird is opened (it was already),
so its contents cost nothing until then.

## Smoother scrolling

- **Backdrop photo:** the blur used to change on every scroll frame, which
  re-blurred the whole photo each time. It now changes in steps of 2, so it is
  re-blurred far less often, and not at all once fully blurred. The photo
  sits in a `RepaintBoundary` and is decoded at 1080 wide (`cacheWidth`),
  not at its full size.
- **Bird card pictures:** each painted picture is in a `RepaintBoundary`,
  so it is painted once and kept as a cached layer while the list scrolls.

## Files

| File | Change |
|---|---|
| `lib/kiosk_controller.dart` | `firstCards`, `stagedBirds`, `restLoaded`, `startStaging()`, `loadRest()`, `loadRestSoon()`; search, filter and sort load everything; idle reset restarts staging; timer cancelled on dispose |
| `lib/bird_widgets.dart` | `BirdSection` builds `stagedBirds`; `_FadeIn`; picture `RepaintBoundary`; `openBirdSheet` calls `loadRestSoon()` |
| `lib/main.dart` | `startStaging()` at start; scroll listener loads the rest; stepped blur, `RepaintBoundary` and `cacheWidth` on the backdrop |
| `lib/guide.dart` | The tour loads the rest when it starts |
| `test/widget_test.dart` | 4 cards at first, 8 after 4 seconds (also after the idle reset) |

## Limits

- With only 8 birds, the gain is mostly from the cheaper backdrop blur and
  from not building every card before the first frame. The staging pays off
  more as more birds are added.
- Nothing was measured on the device (the owner tests the app). If scrolling
  still stutters on the kiosk tablet, the next candidates are using less
  frosted glass (each glass pill is a live blur) and lowering the blur on the
  photo.

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50; not opened and the test was
  not run.
