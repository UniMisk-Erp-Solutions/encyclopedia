# Filters apply as soon as they are tapped

## Purpose
Visitors no longer have to press "Show N birds" for a filter to take effect.

## How it works
- Each tap on a filter choice in the sheet applies it to the bird list at once.
- **Clear all** removes the filters at once.
- Closing the sheet by swiping it down, tapping outside it or pressing Back keeps the chosen filters.
- Both buttons stay. "Show N birds" now only closes the sheet.

## Technical details
`lib/bird_widgets.dart`: `_FilterSheetState._apply` updates the sheet and calls `KioskController.setFilter`; the choices and Clear all use it. `openFilterSheet` no longer waits for a result.

## Steps
1. Add `_apply` to the sheet state.
2. Use it for the choices and Clear all.
3. Let the Show button just close the sheet.
