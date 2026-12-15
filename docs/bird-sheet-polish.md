# Fix: Bird detail card polish

## Purpose

Four small fixes inside the bird detail sheet, from the owner's feedback on
2026-12-14:

1. Remove the "Call coming soon" line under the audio player.
2. The common name was sometimes cut off at the bottom.
3. Make the About text a little lighter.
4. The Fun Facts picture covered the card's right border; move it inside.

All changes are in `lib/bird_widgets.dart`.

## 1. No caption under the audio player

`_BirdCall` is now just the glass player (play button and sound wave, still
faded at 60 % until recordings exist). Its caption and its unused
`controller` were removed. It sits 8 units above the bottom so it lines up
with the scientific name.

## 2. Common name no longer cut off

**Cause:** the name had `maxLines: 2` with a tight line height of 1.1.
- A long name such as "Black-winged Stilt" needs three lines next to the
  audio player.
- Flutter then clips the text to two lines, and the tight line height made
  the cut fall through the bottom of the letters.

**Fix:** no line limit, line height 1.2 (room for g, p, y and Gujarati
vowel marks), and size 92 instead of 100. Most names now fit on one or two
lines.

## 3. Lighter About text

The About paragraph uses Inter **Light (300)** instead of Regular (400). Its
size (42), colour and line height (1.5) are unchanged.

## 4. Fun Facts picture inside the border

The picture was 220 × 200, touching the card's right and top/bottom edges,
with only its right corners rounded. It is now 200 × 168, with 22 units of
space on the right and 18 above and below, and all four corners rounded
(40). It still fades in from the left.

## 5. Picture blended into the card

The owner found the picture's top edge looked like a border. The picture now
starts at the top of the sheet's content (880 units tall) and is masked with a
`ShaderMask` (`BlendMode.dstIn`): transparent at the very top, fully visible
from 26 % to 52 %, then fading to nothing at the bottom. The old dark-to-solid
gradient drawn over it was removed, so the glass card shows through both ends
and there is no hard edge. The back button still sits on the faded top area,
and the name sits on the faded bottom. The thin rim at the top of the sheet
itself is unchanged.

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50; the owner tests the app.
