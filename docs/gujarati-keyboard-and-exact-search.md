# Gujarati keyboard and exact-run name search

## 1. Gujarati keyboard in Gujarati mode
Android cannot be told by an app to switch the phone's own keyboard to Gujarati (and a kiosk phone may have no Gujarati keyboard at all). So while the language is Gujarati, the search box uses the app's own keyboard (`lib/gujarati_keyboard.dart`) and the phone's keyboard stays hidden (`keyboardType: TextInputType.none` in `_SearchFieldState`, `lib/bird_widgets.dart`). Only Gujarati can be typed. In English the phone's normal keyboard is used, as before.

- **Keys.** Page 1: the consonants (ક ખ ગ ઘ ઙ ... ળ, ક્ષ, જ્ઞ), the signs ં ઃ ઁ and the virama ્, and the vowel signs (ા િ ી ુ ૂ ૃ ે ૈ ો ૌ) on a dotted circle. Page 2 (the "અ આ" key switches pages): the vowels અ આ ઇ ઈ ઉ ઊ ઋ એ ઐ ઓ ઔ ઍ ઑ and the digits ૦-૯. Also space, backspace (hold to repeat; it removes one letter or sign at a time) and a search key that closes the keyboard.
- **How it works.** The keys add to or remove from the search text through `KioskController.setQuery`; the box follows it (`_sync`). The keyboard is shown by `KioskShell` (`lib/main.dart`) when `KioskController.gujaratiKeyboard` is true (Gujarati and the box has the cursor). The bird sheet leaves blank room under the list while it is shown so the last birds can scroll above it. The keyboard sits in a `TextFieldTapRegion`, so touching it does not count as touching outside the box.

## 2. Search: letters in a row, names only
`Bird.matchesName` (`lib/birds.dart`) now says a bird matches only when the typed text appears as one unbroken run of characters inside its English name, its Gujarati name or its scientific name, each checked on its own (capitals, apostrophes, hyphens and extra spaces are ignored as before). So "abc" shows only names that contain "abc" in a row, not a name with an a, a b and a c in different places.

The old search also matched across the end of one name and the start of the next (spaces were ignored), and matched the other details (habitat, food, origin, season). Both are gone: it is names only. The chosen sort order is kept (no "name first, details after" grouping any more), and a multi-word search such as "great cre" still works because the space is part of the run.
