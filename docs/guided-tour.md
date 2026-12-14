# Feature: Guided tour (Help button)

> **Update 2026-12-14 (later):** the Favourites (heart) step was removed with
> the hearts, so the tour has 10 steps. See
> [search-focus-and-icon-buttons.md](search-focus-and-icon-buttons.md).
>
> **Update 2026-12-14:** the tour now has 11 steps. The Explore on Map step
> was removed with the button. Step 6 (swipe up) highlights the whole sheet
> and waits until it is swiped to full screen. See
> [staff-settings-and-layout.md](staff-settings-and-layout.md).

## Purpose

From the owner's request on 2026-12-14:

- **Guided tour:** the Help (?) button should start a guide that walks
  visitors through the app step by step. It should point at the first bird
  card and say "tap to open". While it runs, the background is blurred and
  only the part being explained is clear, glowing with a heartbeat pulse. It
  should also tell visitors that the list scrolls.
- **Hero line removed:** the short line under "Explore the vibrant birdlife
  of Gujarat" was taken out of the hero.

## What the visitor sees

Tapping **?** dims and blurs the whole app. One part stays sharp, with a warm
glowing outline that slowly brightens and fades, like breathing. A glass card
explains it and shows "Step n of 12", **Skip tour** and **Next**. The page
scrolls by itself so the highlighted part is on screen.

| # | Highlights | Says | How it moves on |
|---|---|---|---|
| 1 | Nothing (whole screen blurred) | Welcome, what the guide is | Next |
| 2 | Search bar | Type a bird's name to find it | Next |
| 3 | Sort pill | A–Z or Z–A order | Next |
| 4 | Filter pill | Region, season, migration, habitat | Next |
| 5 | First bird card, with a pulsing finger | Tap this card to open it | **Visitor taps the card** |
| 6 | Picture area of the open sheet, with a swipe-up hand | Drag the card up for full screen, or scroll | Next (dragging works during the step) |
| 7 | Explore on Map button | See where you are | Next |
| 8 | Sheet's back button, with a pulsing finger | Tap back to return to the list | **Visitor taps back** (or closes the sheet) |
| 9 | Heart on the first card | Tap the heart on birds you like | Next (the heart can be tapped) |
| 10 | The bird list, with a swipe-up hand | More birds below; swipe up | Next (the list can be scrolled) |
| 11 | Language button | English and Gujarati | Next (it can be tapped) |
| 12 | ? button | Tap ? any time to replay | **Done**, or **All tips** (opens the old tips sheet) |

Steps 5 and 8 have no Next button. The card says, in the glow colour, "Tap the
glowing card (or back button) to continue." Everything outside the
highlighted part ignores touches during the tour. Touches inside it reach the
app only on steps meant to be tried (5, 6, 8, 9, 10, 11).

If the list has no birds (for example, a filter matches none), step 5 shows
Next instead, and it skips the sheet steps.

The tour follows the language setting, and every text is in English and
Gujarati.

## How it works

All the code is in `lib/guide.dart`.

- **`Guide`** is a single `ChangeNotifier` (`Guide.instance`). It holds the
  current step, the `KioskController` (for language), a `GlobalKey` for each
  `GuideTarget`, and the app's `navigatorKey`. Its methods:
  - `start(controller)`, `next(found:)` and `end()` run the tour.
  - `birdOpened()` is called by `openBirdSheet`. On step 5 it moves to step
    6 after 450 ms, once the sheet has slid in.
  - `birdClosed()` runs when the sheet's future completes. If a sheet step
    is showing, it jumps to step 9.
- **`guideTarget(target, child)`** wraps a widget in a `KeyedSubtree` with
  that target's key. Wrapped widgets:

  | Where | Targets |
  |---|---|
  | Header (`main.dart`) | language, help |
  | Bird list (`bird_widgets.dart`) | search, sort, filter, bird grid, first card, first card's heart |
  | Bird sheet | picture area, Explore on Map, back |

- **`GuideLayer`** is placed in `MaterialApp.builder` as a stack above the
  Navigator. That puts it above every page and the modal bird sheet. It is
  wrapped in `Material` for the buttons. On every animation frame it:
  1. Measures the target's rectangle in its own coordinates (via
     `localToGlobal` with itself as the ancestor). It enlarges the
     rectangle by 14, keeps it on screen and caps it at 45 % of the height.
  2. Blurs (sigma 14) and darkens (50 %) everything except that rounded
     hole. It does this with a `BackdropFilter` inside a `ClipPath` that uses
     even-odd fill.
  3. Paints the glow: a blurred warm ring (`#F6D9A6`) around a steady cream
     outline. The ring's size, brightness and softness follow
     `_breathe(t)` (`0.5 − 0.5·cos 2πt`). That is a slow, even rise and
     fall over 3.2 s, with no sudden jumps. The changes are small (about
     4 units larger and 30 % brighter at its peak).
  4. Draws the hint: a finger that gently grows and shrinks by 5 %, or a
     swipe-up hand that rises and fades over the same 3.2 s.
  5. Places the card below the hole, above it, or pinned to the bottom,
     whichever has room.
- **Touches:** `_HoleBlocker` is a `RenderProxyBox` whose `hitTest` takes
  every touch, except touches inside the hole on pass-through steps. Those
  fall through to the app underneath.
- **Scrolling into view:** when the step changes, `Scrollable.ensureVisible`
  runs on the target with that step's alignment. This works for the main
  list and inside the sheet. The sheet's `ListView` now builds all its
  children (`scrollCacheExtent` 4000) so the Explore on Map and back buttons
  can always be found.
- **"All tips"** on the last step opens the old Help sheet through
  `Guide.instance.navigatorKey`. The Help sheet gained a tip about the ?
  button.

## Files

| File | Change |
|---|---|
| `lib/guide.dart` | New: steps, `Guide`, `GuideLayer`, glow, hole blur and touch blocking |
| `lib/main.dart` | Hero accent line removed; tour layer in `builder`; `navigatorKey`; ? starts the tour; language and help marked as targets |
| `lib/bird_widgets.dart` | Targets marked (search, sort, filter, grid, first card, heart, sheet picture, map, back); `openBirdSheet` tells the guide when it opens and closes; `BirdCard.first`; tip about ? |
| `test/widget_test.dart` | Help now checks the tour (welcome, Next, Step 2 of 12, Skip) |

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50. The app was not opened or
  tested; the owner tests it.

## Limits

- The tour does not walk through the Filter sheet or the map page; it only
  points at them.
- Android's back button during the tour works as usual: it closes a sheet,
  or leaves the app on the home screen. It does not end the tour on its own.

## Changes

- **2026-12-14:** the first glow beat twice every 1.3 s like a heartbeat.
  The owner found it too fast and flashy, so it became one slow, smooth
  breath every 3.2 s with a smaller change in size and brightness.
