# Size, weight, breeding, mating and habitat details; clean descriptions

## Purpose
- Five more facts for every bird, in English and Gujarati: Height / Size, Weight, Breeding Season, Mating Season and Preferred Habitat. They come from `Nal_Sarovar_Bird_Physical_Breeding_Habitat_English.xlsx` and are shown in the bird page's details card and added to the final Excel sheet.
- The "In simple words" description no longer contains source notes. The "(52 eBird records)" counts and the "Gujarat bird list calls it: ..." wording are removed; only facts about the bird remain (for example "It is a common winter visitor.").

## Technical details
- `tool/details.json` holds the English text and the Gujarati translation of the five columns for the 60 birds. Size and weight are translated by rules in `tool/gujarati.py` (`measure`: numbers unchanged, units સેમી/કિગ્રા/ગ્રામ); breeding season, mating season and habitat were translated by hand-reviewed drafts. They need review by a Gujarati speaker.
- `tool/gujarati.py`: `clean_about` (English) and `about` (Gujarati) build the description without sources.
- `tool/gen.py` writes `size`, `weight`, `breeding`, `mating`, `habitat` (`Label(en, gu)`) into `lib/birds_data.dart`; `lib/birds.dart` has the fields; `_DetailsCard` in `lib/bird_widgets.dart` shows five new rows.
- Excel: `tool/merge_details.py` adds columns S to W to "Final 60 Birds" and rewrites column J; `tool/xg.py` then adds the Gujarati sheet (with the five columns) and saves `Nal_Sarovar_60_FINAL_v2.xlsx` next to the other workbooks. The older workbooks are unchanged.

## Steps to change
1. Edit `tool/details.json` or `tool/gujarati.py`.
2. Run `tool/gen.py` (app data), then `tool/merge_details.py <tmp.xlsx>` and `tool/xg.py <tmp.xlsx>` (Excel), then build.

## World population as digits
The world population text no longer says things like "Not accurately counted" or "Large". It is digits only, and estimates start with "approx." (Gujarati: આશરે). Gujarati uses lakh/crore comma grouping. See `pop_en`/`pop_gu` and `POP_FIXED` in `tool/gujarati.py`. Words such as "tens of thousands" became ranges (10,000–90,000); the five entries with no figure at all (e.g. "Large; exact count not available") got cautious lower bounds (approx. 100,000+ or 1,000,000+) from general knowledge and need checking. The Excel version is `Nal_Sarovar_60_FINAL_v3.xlsx`.
