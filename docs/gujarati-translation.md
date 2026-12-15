# Gujarati translation of the bird data

## Purpose
When the language is Gujarati, every bird text shows in Gujarati: the name, the description, arrival and start-of-migration months, place, distance, eating habit, extinction risk, population trend, world population and the fun-fact line.

## Technical details
- All translations are in `tool/gujarati.py` (names, months, places, status phrases, eating habits, trend and population texts). `tool/gen.py` writes both languages into `lib/birds_data.dart` as `Label(English, Gujarati)`.
- The description ("In simple words") follows three patterns in the sheet, so it is built from templates plus the translated name, place and status phrase.
- `Bird` fields startMonth, startLocation, distance, dietText, conservationText, trend and population are now `Label`s; the bird page picks the language with `.of(gujarati)`.
- Large numbers use lakh (લાખ) and crore (કરોડ), as Gujarati readers expect. Other digits stay 0-9. Scientific names stay in Latin.
- `tool/xg.py` makes `Nal_Sarovar_60_FINAL_Gujarati.xlsx`: the final workbook plus a "ગુજરાતી" sheet with the same columns in Gujarati.
- These are first translations by Claude. Bird names especially (many birds have no common Gujarati name, so some use the English name in Gujarati letters) should be checked by a Gujarati speaker, then edited in `tool/gujarati.py` and regenerated.

## Steps to change a translation
1. Edit the text in `tool/gujarati.py`.
2. Run `tool/gen.py` (app data) and `tool/xg.py` (Excel), then build.
