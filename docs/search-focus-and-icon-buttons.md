# Fix: Search only opens when tapped; icon-only Sort and Filter; no count or hearts

## Purpose

From the owner's feedback on 2026-12-14:

1. The search bar (and keyboard) opened by itself, for example after applying
   a filter, closing a bird card, or tapping Help or Language. It should open
   only when the search bar is tapped.
2. Don't show the number of birds next to "Explore the Birds".
3. Sort and Filter should be icons only, without words.
4. Remove the like (heart) buttons.

## 1. Search opens only when tapped

**Cause:** Flutter remembers which field had focus on a page. When a sheet
closes (the Filter sheet, the bird card, Help, settings), it gives focus back
to that field. So once the search bar had been used, it took focus again,
and the keyboard opened, whenever any sheet closed.

**Fix** (`_SearchField` in `lib/bird_widgets.dart`):

- The search field has its own `FocusNode`, created with
  `canRequestFocus: false`, so it ignores focus handed back by closing sheets.
- A `Listener` on the search bar sets `canRequestFocus = true` the moment a
  finger touches the bar. The bar's own tap then focuses it: tapping the
  text field, the magnifier or anywhere on the glass all work.
- When the field loses focus, `canRequestFocus` goes back to `false`.
- Tapping outside, or tapping × (clear), removes focus.

## 2. No bird count

The "8 birds" text next to the "Explore the Birds" heading was removed.

## 3. Icon-only Sort and Filter

Both are round glass buttons, 92 units across, the same height as the search
bar.

| Button | Icon | State shown by |
|---|---|---|
| Sort (key `sort`) | `sort_by_alpha` (A↓Z) | Turns upside down, animated, when the order is Z–A (keys `sort-az` / `sort-za`) |
| Filter (key `filter`) | `tune` (sliders) | A small cream circle with the number of active filters (key `filter-count`) |

For screen readers, both have spoken labels ("Sort A to Z", "Filter").

The tour and Help text now describe them as "the A–Z button" and "the
sliders button".

## 4. No like (heart) buttons

- Removed from the bird cards and from the bird sheet.
- Removed from `KioskController`: `isFavourite`, `toggleFavourite` and the
  favourites set.
- The tour's "Favourites" step was removed, so the tour has 10 steps. After a
  bird card closes, the tour goes to the "Scroll for more" step.
- The Help tip about the heart was removed.

## Files

| File | Change |
|---|---|
| `lib/bird_widgets.dart` | Search focus gate; count removed; icon-only Sort/Filter with badge; hearts removed; tip text |
| `lib/kiosk_controller.dart` | Favourites removed |
| `lib/guide.dart` | `firstHeart` target and step removed; 10 steps |
| `test/widget_test.dart` | Counts checked by number of cards; sort and filter checked by keys; "Step 2 of 10" |

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50; the owner tests the app.
