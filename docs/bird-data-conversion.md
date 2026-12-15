# Bird data conversion (60 birds)

## Purpose
Replace the 8 sample birds with the 60 birds from `Nal_Sarovar_60_FINAL.xlsx`, fully on the device (no network), without slowing the app.

## Technical details
- `lib/birds_data.dart` is generated from the sheet (`tool/gen.py`, helper `tool/xl.py`). Do not edit it by hand.
- `lib/birds.dart` holds the model and filter values. Each `Bird` now has: arrival month, season, where it starts, distance, diet (text and group), IUCN status (text and group), population trend, world population, picture and optional audio.
- Pictures: `assets/birds/N.jpg` (N = serial number), shrunk to at most 1400 px wide (6.8 MB for 60). Audio: `assets/audio/N.mp3`, mono 48 kbps, first 40 s (3.7 MB for 58). Made by `tool/conv.py` with ffmpeg.
- Birds 5 and 50 have no recording, so the call button is hidden for them.
- The sheet is English only, so these texts show in English in Gujarati mode too. Labels, titles and filter choices have Gujarati.
- Filters: Origin (derived from the start location), Arrival season, Migration status (resident if present all year), Eating habit and Extinction risk. The old Habitat filter is gone because the sheet has no habitat.
- Bird page: Arrives / Comes From / Distance row, a Details card (starts migrating, eating habit, extinction risk, trend, world population), About, Fun Facts (travel line).

## Keeping it smooth
- Only the first 4 (2 columns) or 6 (3 columns) cards are built at first. Batches of 12 are added after 3 s, when the visitor scrolls near the end, searches or filters.
- Pictures decode no larger than shown (`cacheWidth`), so 60 pictures stay cheap in memory.
- Audio is read only when play is tapped, by a small native player (`MainActivity.kt`, channel `kiosk/audio`, `lib/bird_audio.dart`). No plugin was needed. It stops when the bird page closes or the app goes to the background.

## Steps to update the data later
1. Edit the sheet and put new pictures and audio in the Pictures and Voice folders.
2. Run `tool/conv.py` for the files, then `tool/gen.py` for `lib/birds_data.dart` (paths are at the top of each script).
3. Build and install.
