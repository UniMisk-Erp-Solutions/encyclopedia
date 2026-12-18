# Details card text, blurred bird sheet, new sort icon

## 1. Details card (About section)
In the card with Starts migrating, Eating habit ... Preferred habitat (`_DetailsCard`, `lib/bird_widgets.dart`): the value text is lighter (weight 500 to 300) and the headings are 1 px bigger (30 to 31, still extra bold italic). The three facts under the bird's name (Status, Arrives, From) are unchanged.

## 2. Blurred background behind the bird sheet
The bird page opens through its own route, `_BlurredSheetRoute` (a `ModalBottomSheetRoute` whose barrier blurs what is behind, sigma 14, growing as the sheet comes up), so the home page text behind a half-open sheet no longer shows through and clashes with it. A low-end phone (`Kiosk.lite`) cannot blur, so there the dimming is stronger instead (0.6 against 0.3). Tapping the blurred area or dragging the sheet down still closes it.

## 3. Sort button
The button (`lib/bird_widgets.dart`, `BirdControls`) no longer shows the A-to-Z sort icon turned upside down and the arrows. It is now a round (cycle) arrow with **AZ** or **ZA** inside. Each time the order really changes (A-Z to Z-A and back) the arrow turns half a turn, always the same way, and the letters change with it. `KioskController.sortTaps` counts the changes for the turning. The widget keys `sort-az` / `sort-za` are now on the letters; the first tap from the shuffled order still gives A-Z.

## Update: thinner arrows, bigger letters
The cycle arrow was drawn with a heavy icon that hid the letters. It is now drawn by `_CycleArrowPainter` (`lib/bird_widgets.dart`): two thin 4 px curved arrows with small heads, on an 80 px circle. The AZ / ZA letters are larger (25 to 34 px, extra bold).

## Update: smaller arrows
The cycle arrow is smaller: 66 px across (was 80), 3.5 px lines, smaller heads, and the AZ / ZA letters 30 px (was 34) so they still fit inside.

## Update: a single arrow

The round AZ/ZA cycle icon was replaced by one arrow. It points up when the list is sorted A to Z and down when sorted Z to A, turning smoothly between the two (`AnimatedRotation` on `Icons.arrow_upward_rounded` in `BirdControls`, `lib/bird_widgets.dart`). The old `_CycleArrowPainter` was removed.

## Update: letters with an arrow beside them

The sort button shows the letters first, then one arrow beside them: "AZ" with an up arrow when sorted A to Z, "ZA" with a down arrow when sorted Z to A. The arrow turns between the two. This replaces the arrow-only version above (`BirdControls` in `lib/bird_widgets.dart`).
