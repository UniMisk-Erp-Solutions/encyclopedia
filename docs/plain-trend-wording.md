# No opposing words side by side

## Purpose
Wording such as "Stable (uncertain)" reads as a contradiction. Such pairs were replaced with one clear statement, in English and Gujarati.

## Changes
| Before | After |
| --- | --- |
| Stable (uncertain) | Uncertain |
| Stable (declining in Europe) | Stable worldwide |
| Stable to increasing | Stable |
| It is a common to uncommon winter visitor. | It is a winter visitor. |
| It is an uncommon to common resident and local migrant. | It is a resident that also moves around nearby areas. |

## Technical details
- `tool/gujarati.py`: `TREND_EN` gives the English wording shown; `TREND` and `STATUS` hold the Gujarati; `clean_about` rewrites the two About sentences.
- `tool/gen.py`: uses `TREND_EN` for the trend.
- `lib/birds_data.dart`: regenerated.

## Steps
1. Add the new wording in `tool/gujarati.py`.
2. Run `tool/gen.py`, `dart format lib`, build and install.

## Not done
The PDFs and Excel sheets still have the old wording.
