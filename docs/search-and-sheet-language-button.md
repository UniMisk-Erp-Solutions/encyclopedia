# Better search, and a language button on the bird page

## Search
- The old search only matched the English name, Gujarati name or scientific name as one exact piece of text, so "baillons crake", "grebe crested", "bar headed" (for Bar-headed Goose) or a name typed with extra spaces found nothing.
- Now (`normalizeSearch`, `BirdSearch` in `lib/birds.dart`; `shownBirds` in `lib/kiosk_controller.dart`): capitals, apostrophes, hyphens, extra spaces and the invisible joiner marks of some Gujarati keyboards are ignored; the typed words can be in any order and each must be found; and besides the names it also finds birds by status (resident, migratory), arrival month, where they come from, habitat and food. Birds whose name matches are listed first, then the others; each group keeps the chosen sort order.

## Language button on the bird page
A round EN / ગુ button at the top right of the bird page (`sheet-language`), same place and size as the back button on the left. It switches the whole app's language, like the one on the home screen. Like the back button it turns solid dark as the page scrolls under it (`_BackButton`, now with an optional label and tap action).
