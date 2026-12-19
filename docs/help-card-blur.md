# Help card focus: blurred background, solid card

## Purpose
When Help is open, the page behind should not compete with the help text.

## How it works
- The page behind the Help card is blurred and dimmed.
- The card is nearly solid (97% opacity, before 72%).
- The blur also runs on low-end phones (lighter strength), for this card and no change elsewhere.

## Technical details
`lib/bird_widgets.dart`: `showGlassSheet(..., focus: true)` opens the sheet on `_BlurredSheetRoute` with `blurOnLite`. Only `openHelpSheet` uses it.

## Steps
1. Add the `focus` option to `showGlassSheet`.
2. Turn it on in `openHelpSheet`.

## Update: stronger

The background is now heavily blurred (strength 40, on all phones) and the Help card is fully solid. This replaces the 97% opacity and lighter low-end blur described above.

## Update: the tour card

The Help (?) button starts the guided tour (`lib/guide.dart`), not the tips sheet. The tour card is now fully solid and the page around the highlighted part is heavily blurred (strength 30, on all phones) and dimmed. The tips sheet (opened with All tips at the end of the tour) keeps the changes above.
