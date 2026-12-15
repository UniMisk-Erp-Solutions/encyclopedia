# Feature: Bird details sheet, search bar and no tab bar

> **Update 2026-12-14 (latest):** the call caption was removed, the name no
> longer has a 2-line limit, the About text is Inter Light, and the Fun
> Facts picture is inset ([bird-sheet-polish.md](bird-sheet-polish.md)).
>
> **Update 2026-12-14 (later):** "Explore on Map" and the map page were
> removed from the bird sheet
> ([staff-settings-and-layout.md](staff-settings-and-layout.md)).
>
> **Update 2026-12-14:** the ? button now starts a guided tour
> ([guided-tour.md](guided-tour.md)); the tips sheet described below opens
> from the tour's last step ("All tips").

## Purpose

Third pass on the UI, from the owner's feedback and mock-up on 2026-12-14:

1. Remove the bottom tab bar.
2. Put the search bar right under "Explore the Birds", with Sort and Filter
   beside it.
3. Tapping a bird opens its details as a sheet that slides up from the bottom
   over wherever the list is, covering about 60–70 % of the screen. Scrolling
   or dragging it up makes it full screen.
4. Back returns to exactly where you were.

## How each point was done

### 1. No tab bar

- `_NavBar` and the Explore, Map and More tabs were removed from
  `lib/main.dart`. The app is now one screen: the fixed photo, the header and
  the scrolling bird list.
- `KioskTab`, `tab` and `setTab` were removed from `KioskController`.
- The bird list's bottom padding is now just the system bar plus 60 units.
- Where the old tab content went:
  - **Language:** the header's ગુ / EN button.
  - **Help:** the header's ? button.
  - **About Nal Sarovar:** at the bottom of the Help sheet.
  - **Map:** the "Explore on Map" button on every bird's sheet.

### 2. Search bar with Sort and Filter

One row under the heading:

`[ 🔍 Search birds          × ]  [⇅ A–Z]  [☰ Filter]`

- The search bar (`_SearchField`) is a glass capsule, 92 units high, that
  takes the remaining width. It is always visible, with no open or close
  step. Results update as you type.
- **×** (key `clear-search`) appears once text is typed. It clears the text
  and hides the keyboard. Tapping outside the field also hides the keyboard.
- Sort is now a short **A–Z / Z–A** pill; Filter is unchanged (it shows
  `Filter · n` when filters are on).
- `KioskController` keeps only `query` and `setQuery`. `openSearch`,
  `closeSearch` and `searching` were removed.

### 3. Bird details sheet

`openBirdSheet` in `lib/bird_widgets.dart` opens a transparent modal bottom
sheet containing a `DraggableScrollableSheet`:

| Setting | Value | Effect |
|---|---|---|
| `initialChildSize` | 0.68 | Opens covering 68 % of the screen |
| `snapSizes` | [0.68] | Let go mid-way and it settles at 68 % or full |
| `maxChildSize` | 1.0 | Drag or scroll up to fill the screen |
| `minChildSize` | 0.3 | Dragging below this closes it |

The list behind it stays exactly where it was, under a light dark overlay. A
`ValueNotifier` follows the sheet's size: above 90 % the rounded corners
square off and the content moves down out of the status bar, so at full
screen it looks like a page.

The layout follows the mock-up, top to bottom:

1. Drag handle.
2. **Picture** (860 units tall, fading into the glass): back button (key
   `back`) on the left and the heart (key `favourite`) on the right.
3. Over the bottom of the picture: the **status badge** (Migratory or
   Resident), the **name** (Lora 100, w500), the **scientific name** (Inter
   italic 44), and on the right the **bird call** player.
4. **Facts row** (glass): Migration Season (or "Seen" for resident birds),
   Found In (origins) and Commonly At (main habitat).
5. **About** heading with a short line, then the description.
6. **Fun Facts** card (glass): bulb icon, the fact, and a small picture of
   the bird fading in from the right.
7. **Explore on Map** button (key `explore-map`), which opens `MapPage`.

New bird data in `lib/birds.dart`:

- `months`: for example "Oct – Apr" for the flamingo and "All year" for
  residents.
- `funFact`: one sentence per bird, in English and Gujarati, for all 8 birds.
  These are drafts; have the sanctuary staff check them.

### 4. Back

- The sheet's back button and the Android back button pop only the sheet,
  so the list underneath is untouched, at the same scroll position and with
  the same search and filters.
- `MapPage` (key `map-back`) is pushed above the sheet, so back from the map
  returns to the same bird's sheet.

## Files

| File | Change |
|---|---|
| `lib/main.dart` | Tab bar and tabs removed; shell is photo + home only |
| `lib/bird_widgets.dart` | Search bar row, `BirdSheet` (replaces `BirdPage`), `_BirdCall`, `_FactsRow`, `_FunFact`, `MapPage`; Help sheet scrolls, has About, updated tips |
| `lib/birds.dart` | `months` and `funFact` on every bird |
| `lib/kiosk_controller.dart` | Tabs and search open/close removed |
| `test/widget_test.dart` | New flow: search field, clear, A–Z, bird sheet, Explore on Map, back, Help |

## Testing

- `flutter analyze`: no issues (run on the scratch copy described in
  [offline-phone-install.md](offline-phone-install.md)).
- The widget test was updated for the new flow but not run. As the owner
  asked, app testing is left to the owner.

## Limits and next steps

- **Share** (in the mock-up) was left out: a public kiosk has no account to
  share from, and it would need an extra package. A QR code linking to the
  bird would suit a kiosk better.
- The bird call player is shown faded until recordings are added.
- The bird pictures are still painted placeholders. Real photos (the `photo`
  field) would make the sheet look like the mock-up.
- The decorative leaf in the mock-up's corner was not added.
