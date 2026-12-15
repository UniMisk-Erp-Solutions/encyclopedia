# Bird pictures as cut-outs in the scene

## Purpose
Show every bird whole and clean, like the design screenshots, instead of cropping it.

## Technical details
- The source pictures are cut-outs with a transparent background. The first conversion saved them as JPEG, which turned the transparency black and made their white outline show as a border, and "cover" cropped heads and legs.
- Pictures are now WebP with transparency (`assets/birds/N.webp`, 4.8 MB for 60, at most 1000 x 1100 px). `tool/fg.txt` (run by `tool/conv2.py`) removes the white outline: it clears near-white pixels within 12 px of the edge. Birds with pale feathers may lose a few specks at the edge.
- `BirdPicture` (`lib/art.dart`) draws a soft green glow (the same greens as the glass cards, so there is no visible edge) and the bird on top, fitted inside the box with `BoxFit.contain`, so nothing is cut. Size and height are set per use: cards, bird page, Fun Facts thumbnail.
- On the bird page only the scene fades into the glass; the bird stays solid.
- Audio: the call button was missing for most birds because the data file was generated before the audio conversion finished. It was regenerated, so 58 birds have it. A "Listen to its call" caption sits under the button (it shows "Playing…" while a call plays).

## Steps to change
Run `tool/conv2.py` (pictures), then `tool/gen.py` (data), then build.

## Centering and glass (later change)
- `tool/crop.py` trims the empty transparent margin around each bird, so every bird is centred in its box whatever the original picture's padding.
- The home card (`_GlassSheet` in `lib/main.dart`) is more transparent (alpha 0.3 to 0.52) so the blurred photo shows through as frosted glass.
