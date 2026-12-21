# Behaviour details on the bird page

## Purpose
Six extra cards in each bird's About section, for all 60 birds, in English and Gujarati.

## The cards
- **Activity pattern:** day, night, day and night, or dawn and dusk.
- **Hunting method:** how the bird finds and catches food.
- **Social behavior:** alone, pairs or flocks, and what it flocks with.
- **Nest and eggs:** the kind of nest and the usual number of eggs. For birds that breed far away this describes where they breed, not Nal Sarovar.
- **Ecological role:** what the bird does for the wetland.
- **Best time to spot:** general advice by how the bird lives, not counts taken at Nal Sarovar.

## Accuracy
Written from general knowledge of each species, with no source checked. Clutch sizes are typical ranges. The Gujarati wording needs a native check, as with the other Gujarati text. Not added: lifespan, plumage phases and look-alike species, which need a source or an expert.

## Where the text comes from
The text is the project Excel `Nal_Sarovar_60_Updated_Behaviour_Details_v3.xlsx` (columns AB to AM, English then Gujarati), copied into `tool/behaviour.json`. To change a card, change the Excel, copy the columns into `tool/behaviour.json` again and rerun `tool/gen.py`.

- Activity pattern: when the bird is active and how it spends the day.
- Ecological role: four lines (Role, Feeds on, Eaten by, Benefit). It is written per group of similar birds.
- The flamingos' role is "Omnivore" in the app; the v3 Excel still says "Primary consumer" for them.

## Technical details
- `tool/behaviour.py` reads `tool/behaviour.json`; `tool/gen.py` writes the text into `lib/birds_data.dart`, keeping the line breaks.
- `lib/birds.dart` has six new `Bird` fields (`activity`, `foraging`, `social`, `nest`, `role`, `bestTime`).
- `lib/bird_widgets.dart` (`_DetailsCard`) shows them after Flying speed; the last card (Best time to spot) is full width.
- The PDFs are not regenerated.

## Steps
1. Edit the Excel and copy it into `tool/behaviour.json`.
2. Run `tool/gen.py` from the scratchpad folder, then `dart format lib`, build and install.

## Update: Ecological role layout

Ecological role is a full-width card, the last one on the page. Each line (Role, Feeds on, Eaten by, Benefit) is on its own line with the topic in bold (`_cellText` in `lib/bird_widgets.dart`). Best time to spot now sits next to Nest and eggs.
