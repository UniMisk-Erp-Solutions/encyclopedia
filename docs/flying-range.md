# Flying range on the bird page

## Purpose
Each bird page now says how fast the bird usually flies, as a range with units.

## What the visitor sees
A card in the details section: **Flying range**, e.g. "approx. 60–80 km/h" (Gujarati: ઉડાન રેન્જ, "આશરે 60–80 કિમી/કલાક"). Nothing else is added to it.

All 60 values are marked "approx." because they are estimates from general knowledge and were not checked against a source.

## Technical details
- `tool/sheet_extra.json`: `flying_range` per bird, taken from the updated flight speed sheet.
- `tool/gen.py`: writes `flyingRange` with "approx." and the unit.
- `lib/birds.dart`: `Bird.flyingRange`.
- `lib/bird_widgets.dart`: `_DetailsCard` shows it as the last card, full width.

## Excel
`Nal_Sarovar_60_FINAL_Flying_Range.xlsx` (Downloads folder) has the flying range column and leaves out the evidence, typical speed, speed evidence and source link columns (AA, AB, AD, AE of the previous sheet).

## Steps
1. Put the ranges in `tool/sheet_extra.json`.
2. Run `tool/gen.py`, `dart format lib`, build and install.
