# Details card alignment

## Purpose
Text in the details cards (reported on Extinction risk) must stay inside its card.

## How it works
Each row of two cards is now a `Table` with `TableCellVerticalAlignment.intrinsicHeight`. It lays both cards out for real and gives the row the taller height. Before, `IntrinsicHeight` worked the height out ahead of layout.

## Technical details
`lib/bird_widgets.dart`, `_DetailsCard`. A last card on its own (Flying range) is full width.

## Checks
A temporary off-device render of all 60 birds (Segoe UI as a stand-in font; Gujarati mode also with text scaled 1.3) found no text outside a card. The overflow was not reproduced, so it still needs a check on the kiosk.
