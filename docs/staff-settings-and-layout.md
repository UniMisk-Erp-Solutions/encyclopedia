# Feature: Staff settings, 2/3-column layout, map button removed, tour swipe fix

> **Update 2026-12-14:** the hearts were later removed from the cards
> ([search-focus-and-icon-buttons.md](search-focus-and-icon-buttons.md)).

## Purpose

From the owner's requests on 2026-12-14:

1. Remove "Explore on Map" from the bird details sheet.
2. Holding the bird logo next to "Nal Sarovar" for 5 seconds should open
   password-protected settings, in the same glass style. The demo password is
   `578319`.
3. The settings offer two layouts: bird cards in 2 columns or in 3 columns.
4. Fix the guided tour's step 6, where swiping up did not work properly.

## 1. Explore on Map removed

- The button is gone from the bird sheet, which now ends with the Fun Facts
  card.
- `MapPage` and `openMapPage` were deleted, and the tour's "Explore on Map"
  step was removed, so the tour now has 11 steps.
- The Help tips line about the map was removed.
- `lib/wetland_map.dart` is kept but no longer used anywhere, so it can be
  brought back later.

## 2. Hidden staff settings

**Opening it**

- `StaffHold` (in `lib/settings.dart`) wraps the header logo. It uses a
  `Listener`: pointer down starts a 2-second `Timer`, and lifting or
  cancelling stops it.
- A normal tap does nothing, so visitors won't notice it.
- After 2 seconds the phone gives a short vibration and the password sheet
  opens.

**Password sheet** (glass, like the other sheets)

- Lock icon, "Staff settings", and a hidden number field (key
  `staff-password`).
- Buttons: **Cancel** and **Unlock** (key `staff-unlock`). The keyboard's Done
  key also submits.
- A wrong password clears the field and shows "Wrong password. Please try
  again." in soft red.
- The password is the constant `staffPassword = '578319'` in
  `lib/settings.dart`. **It is a demo password; change it before the kiosk
  goes live.** It is stored in the app's code, so it is only light
  protection against visitors, not real security.
- `showGlassSheet` now adds the keyboard height to its bottom padding, so
  the field stays above the keyboard.

**Settings sheet**

- "Settings" heading, then **Bird layout** with two choice cards (keys
  `layout-2`, `layout-3`). Each card has a small picture of the grid and a
  tick when chosen.
- The choice applies at once. **Done** (key `staff-done`) closes the sheet.

## 3. 2- or 3-column layout

- `KioskController.columns` is 2 by default; `setColumns` changes it.
- `BirdSection` builds rows of `columns` cards. The gap is 30 units for 2
  columns and 22 for 3 columns.
- `BirdCard(compact: true)` is used for 3 columns. It scales the text,
  badge, heart, arrow, padding and corner radius by 0.68, and uses a taller
  shape (0.74 instead of 0.86) so two-line names still fit. Long names end
  with "…".
- The setting is **not saved**: it goes back to 2 columns when the app
  restarts. Saving it would need a storage package such as
  `shared_preferences`.

## 4. Tour step 6 (swipe up) fixed

**Why it failed**

- Only the picture at the top of the sheet was highlighted, and only up to
  45 % of the screen height.
- So swipes starting lower on the sheet were blocked.
- When the visitor did swipe, the picture scrolled up and the highlight
  slid away with it, sometimes vanishing.

**Now**

- **The whole sheet is highlighted.** The tour target is the whole sheet,
  wrapped in the sheet's builder, so it always matches the visible sheet.
- **The full height counts.** The new `GuideStep.fullHeight` flag skips the
  45 % cap, so a swipe anywhere on the sheet works.
- **The step waits for the swipe.** It no longer has a Next button and says
  "Swipe up anywhere on the card to continue."
- **It moves on by itself at full screen.** When the sheet reaches 97 % of
  the screen, `BirdSheet` calls `Guide.instance.sheetExpanded()`, which
  moves to the "Go back" step.

## Files

| File | Change |
|---|---|
| `lib/settings.dart` | New: `StaffHold`, `openStaffSettings`, password and settings sheets, `staffPassword` |
| `lib/main.dart` | Logo wrapped in `StaffHold` |
| `lib/kiosk_controller.dart` | `columns`, `setColumns` |
| `lib/bird_widgets.dart` | N-column grid; compact cards; Explore on Map and map page removed; whole-sheet tour target; `sheetExpanded` call; keyboard-aware glass sheets |
| `lib/guide.dart` | `sheet` target replaces `sheetTop`/`sheetMap`; swipe step waits and is full height; `sheetExpanded()`; 11 steps |
| `test/widget_test.dart` | Map steps removed; "Step 2 of 11"; staff settings test (2-second hold, wrong then right password, 3 columns) |

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50. The app was not opened; the
  owner tests it.

## Changes

- **2026-12-14:** the hold was first 5 seconds, as requested. The owner found
  that too long, so `staffHoldTime` is now 2 seconds. Change that constant in
  `lib/settings.dart` to adjust it.
- **2026-12-15:** an **Exit application** button was added under Done; see
  [exit-application-button.md](exit-application-button.md).
