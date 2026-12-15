# Bird sheet: diet, status and population merge

## Purpose
Prepare the 60-bird source data for the app by adding four columns from
`Nal_Sarovar_Bird_Diet_Status_Population.xlsx` to the main sheet
`Nal_Sarovar_60_COMPLETE.xlsx` (sheet "Final 60 Birds").

## Technical details
- Output: `Nal_Sarovar_60_COMPLETE_merged.xlsx`, saved next to the original, which is untouched.
- New columns X to AA: Eating Habit (Diet), Extinction Rate (IUCN Red List status),
  Population Trend, Current Global Population (approx.).
- Each bird is matched by common name, and the Sr. No. must also agree. The script stops if any
  name is missing or any number differs. All 60 matched; scientific names and order are identical in both files.
- Only the sheet XML was edited, so links, styles, the frozen header, the filter and the other six sheets are unchanged.
  The filter now covers A to AA.

## Steps
1. Read both workbooks (Python standard library only).
2. Check that name, scientific name, Sr. No. and order agree for all 60 birds.
3. Append the four cells to every row and extend the dimension, filter and column widths.
4. Re-read the result and confirm the original columns and other sheets are unchanged.

## Next
Use the merged sheet as the source when the data is converted into the app's bird data.
