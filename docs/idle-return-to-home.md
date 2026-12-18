# Feature: Return to the home page after 5 minutes idle

## Purpose

A kiosk is used by one visitor after another. If someone walks away from a
bird page, the open filter sheet or the guided tour, the next visitor should
find the home page, not the last person's screen. After **5 minutes with no
activity** the app goes back to a clean home page, from whichever page or
sheet it was on.

## What happens when the 5 minutes pass

| Was open | Result |
|---|---|
| A bird sheet, Filter sheet, Help or staff settings (including the password sheet) | Closed |
| The guided tour | Ended |
| The keyboard | Hidden |
| The search text | Cleared (the search box empties too) |
| Filters and sort order | Reset (no filters, A–Z) |
| The bird list | Scrolled back to the top, showing the sunset photo and "Discover Nal Sarovar" |

**Kept:** the language (English or Gujarati) and the staff's 2- or 3-column
choice. Changing the language back is a visitor's choice; the column choice is
the staff's. Ask if the language should also go back to English.

## What counts as activity

- Any touch anywhere in the app: taps, drags, scrolls (including on sheets
  and during the tour).
- Typing in the search box. The keyboard sends no touches to the app, so
  changes in the controller (the search text, filters, sort, language) are
  counted too.

Nothing is stored or sent anywhere; only the time of the last activity is
kept in memory.

## How it works

- `lib/idle.dart` has **`IdleReset`**, a widget with a `Listener` that notes
  the time of every pointer event (cheap, even while a finger drags). A
  `Timer` fires after the timeout and checks how long ago the last activity
  was. If it was less than 5 minutes ago, it waits for the time that is
  left. Otherwise it calls `onIdle`.
- It is placed in `MaterialApp.builder` above the Navigator, so it sees
  touches on pages, modal sheets and the guided tour.
- It is also a `WidgetsBindingObserver`. Timers can pause while the app is in
  the background, so it checks the elapsed time again when the app comes
  back to the foreground.
- `KioskApp` is now a `StatefulWidget` that owns the `KioskController`, so
  the idle handler can reach it. `KioskShell` receives the controller.
- `_goHome()` in `lib/main.dart`:
  1. `Guide.instance.end()` ends the tour,
  2. `FocusManager.instance.primaryFocus?.unfocus()` hides the keyboard,
  3. `navigatorKey.currentState?.popUntil((r) => r.isFirst)` closes every
     sheet and page,
  4. `KioskController.resetToHome()` clears search, filters and sort and adds
     1 to `resets`.
- `HomeTab` listens for `resets` changing and jumps its scroll to 0. The
  search box (`_SearchField`) listens to the controller and clears its text
  when the query is cleared from outside.
- The time is the constant `defaultIdleTimeout` (5 minutes) in
  `lib/idle.dart`. `KioskApp(idleTimeout: ...)` can override it, which the
  test uses.

## Files

| File | Change |
|---|---|
| `lib/idle.dart` | New: `IdleReset` and `defaultIdleTimeout` |
| `lib/main.dart` | `KioskApp` stateful with the controller; `IdleReset` in the builder; `_goHome()`; `HomeTab` scrolls to top on reset |
| `lib/kiosk_controller.dart` | `resetToHome()` and `resets` |
| `lib/bird_widgets.dart` | Search box follows the controller's query |
| `test/widget_test.dart` | New test: search and open a bird sheet, nothing changes after 9 minutes, after 10 the sheet is closed, all 8 birds show and the search is empty |

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50. The app was not opened and
  the new test was not run; the owner tests the app.
- To try it without waiting, temporarily set `defaultIdleTimeout` to
  `Duration(seconds: 20)`.

## Changes

- **2026-12-15:** after the reset only the first two rows of cards are built,
  and the rest are added a moment later; see
  [staged-loading-and-smooth-rendering.md](staged-loading-and-smooth-rendering.md).

## Update
The inactivity time was shortened from 10 minutes to 5 minutes (`defaultIdleTimeout` in `lib/idle.dart`); everything above now applies after 5 minutes.
