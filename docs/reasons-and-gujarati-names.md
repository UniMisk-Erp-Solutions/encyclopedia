# Reasons for coming to Nal Sarovar, Gujarati names and Gujarati scientific names

## Purpose
The new sheet `Nal_Sarovar_60_Gujarati_Reasons.xlsx` adds data for all 60 birds. The app now uses it for three things:

1. **Gujarati common name** from column Y (replaces the older names).
2. **Likely reason for coming to Nal Sarovar** from column Z, shown on each bird page.
3. **Scientific name in Gujarati letters**, shown instead of the Latin name when the app is in Gujarati.

Column AA (evidence and source) is not used.

## What the visitor sees
- The bird page details card has a new full-width card at the top: **Likely reason for coming to Nal Sarovar** (Gujarati: નળ સરોવર આવવાનું સંભવિત કારણ). The heading says "coming to", not "using".
- In Gujarati mode the scientific name under the bird name, on the list cards and in the QR text appears in Gujarati letters.
- Search also matches the Gujarati scientific name, so the Gujarati keyboard can find it.

## Technical details
- `tool/sheet_extra.json`: per bird number, the Gujarati name (col Y) and the English reason (col Z), read from the sheet.
- `tool/reasons_gu.py`: `SCI_GU` (60 Gujarati scientific names, written by sound) and `REASON_GU` (Gujarati text for the 60 reasons; the sheet only has the reasons in English, so these were translated by Claude and need a native check).
- `tool/gen.py`: takes the Gujarati name from `sheet_extra.json`, and writes two new fields per bird, `scientificGu` and `reason`. It also sets "(Gujarat, India)" for birds 5 and 6 so a rerun keeps the India wording.
- `lib/birds.dart`: `Bird.scientificGu`, `Bird.reason`, `Bird.scientificOf(bool gujarati)`; search texts include `scientificGu`.
- `lib/bird_widgets.dart`: `_DetailsCard` shows the reason cell above the ten cells; list card, bird hero and QR text use `scientificOf`.
- `lib/birds_data.dart`: regenerated (do not edit by hand).

The "In simple words" and population columns in the new sheet are the same as the text the app already produced from the old sheet, so they did not change.

## Steps to update again
1. Put the new values in the sheet, then refresh `tool/sheet_extra.json`.
2. Edit `tool/reasons_gu.py` if the Gujarati scientific name or reason changes.
3. Run `tool/gen.py`, run `dart format lib`, build and install.

## Not done
- The per-bird PDFs and the old Excel were not regenerated, so they still show the earlier Gujarati names.
