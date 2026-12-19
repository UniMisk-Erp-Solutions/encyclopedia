# Comes From, breeding icon, Godwit wording and flying speed

## Purpose
Four small fixes to the bird page.

## Changes
- **Comes From** shows the whole text on as many lines as needed (no "..."), and the three headings in that row line up at the top.
- **Breeding season** has a nest-with-eggs icon (`_NestPainter`) instead of the egg outline, which looked like a water drop.
- **Black-tailed Godwit:** "(one tagged bird)" removed from About and Starts migrating, in English and Gujarati.
- **Flying range** is now headed **Flying speed** (Gujarati: ઉડવાની ઝડપ). The values are unchanged.

## Technical details
`lib/bird_widgets.dart` (`_FactsRow`, `_DetailsCard`, `_NestPainter`), `tool/gen.py` and `tool/gujarati.py` (Godwit), `lib/birds_data.dart` regenerated.

## Steps
1. Edit the layout and labels in `lib/bird_widgets.dart`.
2. Run `tool/gen.py`, `dart format lib`, build and install.

## Update: other tagged-bird notes

The notes were also removed for Demoiselle Crane ("GPS-tagged birds flew to India") and Brown-headed Gull ("tagged birds"), in About and Starts migrating, English and Gujarati. They are now "Kazakhstan" and "Tibetan Plateau".

## Update: the nest icon matches the others

The breeding season icon is a one-colour outline nest with three eggs, with the same size and line style as the other card icons. It follows the theme colour (white on dark, dark on light). `_NestPainter` in `lib/bird_widgets.dart`. It replaces the earlier coloured drawing.
