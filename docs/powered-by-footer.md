# Powered-by footer

## Purpose
Every page ends with the small line "POWERED BY BYTEOSAURUS  |  © 2026", like the start screen.

## Where it shows
- The end of the home page (after the last bird in the Explore list).
- The end of every bird's page (after the QR code).
- The end of the Help tips card and of the staff settings.

It is the same in English and Gujarati. The filter card, the exit question and the tour card are small pop-ups and do not have it.

## Technical details
`PoweredBy` in `lib/theme.dart` (small spaced capitals, 60% cream so it follows the theme), added at the end of the pages in `lib/main.dart`, `lib/bird_widgets.dart` and `lib/settings.dart`.

## Steps
1. Add `PoweredBy`.
2. Put it as the last item of each page.
