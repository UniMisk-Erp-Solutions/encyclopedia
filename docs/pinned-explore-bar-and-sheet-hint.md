# Pinned Explore bar, Home button and bird sheet hint

## Purpose
- As the visitor scrolls the bird list up, the "Nal Sarovar" bar fades away and the "Explore the Birds" heading with the search bar, Sort and Filter stays fixed at the top while the cards scroll underneath it.
- The language button sits at the right end of the Explore heading, next to a Home button that returns to the home page as it was (search, filters and sort cleared, scrolled to the top; the bird order is not reshuffled).
- The bird sheet shows a bouncing down arrow when it opens, and its glass turns solid as it is pulled up.

## Technical details
- `lib/main.dart`: `HomeTab` keeps its `SingleChildScrollView`. The heading and search row (`BirdControls`) are drawn once by `_PinnedBar`, an overlay above the list that follows the sheet's top (`max(0, sheetTop)`), so it scrolls with the sheet and then stays. The list keeps blank room for it. Over the last 120 units its background fades in (almost solid, blurred except on low-end phones). The bar's background ignores touches, so dragging on it still scrolls the list. `_Header` (logo, name, Help) fades out as the sheet nears it; the language button moved from it into the heading row.
- `lib/bird_widgets.dart`: `BirdSection` is split into `BirdControls` (language `language`, Home `home`, search, Sort, Filter; height `controlsHeight`) and `BirdGrid`. `_MoreBelow` is the arrow (`more-below`); it fades after a little scrolling and tapping it scrolls down. The sheet gradient blends to the solid sheet colour between 68% and 94% height.
- `lib/kiosk_controller.dart`: `goHome()` calls `resetToHome(shuffle: false)`.
- An earlier version used a pinned sliver header and left the home page blank; it was reverted and replaced by this overlay.

## Update
The language and Home buttons beside the heading show only once the Explore bar is pinned at the top (they fade in over the last part of the pin). Before that the language button stays in the top bar (key `language`; the pinned copy is `language-pinned`).

## Update 2
The pinned bar now shows a three-dots button (`more-menu`) instead of two round buttons; its menu has Language (`menu-language`) and Home (`menu-home`). In the bird sheet the back button is fixed in the sheet (does not scroll away). The menu position is measured against the page Overlay because the page is scaled to the screen.

## Update 3
The three-dots menu is now a glass card that scales in from the button: rounded, blurred, with a light-green icon chip per row, a divider and a small language tag (EN / ગુ) on the language row. Tapping outside closes it.

## Update 4
The bird sheet back button turns from clear glass to a solid dark circle (dark green on the dark theme, deep olive on the light theme) as the description scrolls up under it (`_BackButton`).
