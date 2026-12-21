# Language button swap animation

## Purpose
The language button on the home page now shows the change: when the language is switched, the letters swap places.

## How it works
- The button shows an "A" and the Gujarati letter "અ" (one on top, one below, on a diagonal) with a pair of small circular arrows between them.
- Switching English to Gujarati: "A" slides down while "અ" slides up, and the circular arrows turn half a circle. Switching back swaps the letters again and the arrows keep turning the same way.
- The slide takes about half a second with a smooth start and stop.
- It is on the home page button and on the language button inside the bird card.

## Technical details
`SwapLanguageIcon` in `lib/theme.dart` (two `AnimatedPositioned` letters and a turning `AnimatedRotation` of the circular arrows drawn by `_CycleArrows`), used by the language button in `lib/main.dart` and the bird sheet's language button (`_BackButton` in `lib/bird_widgets.dart`). The old picture (`LanguageIcon`, `assets/logos/language.png`) is no longer shown.

## Steps
1. Add `SwapLanguageIcon`.
2. Pass it the current language from the home bar and the bird sheet.
