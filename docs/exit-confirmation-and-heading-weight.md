# Exit confirmation, and bolder About headings

## Exit confirmation
When someone presses Back (or uses the back gesture) on the home page, the app no longer closes at once. A box in the app's style asks "Exit the app? Are you sure you want to quit the application?" (Gujarati too, following the chosen language) with two buttons: **Stay** (closes the box) and **Exit** (leaves the app). Back on a bird page or the filter sheet still just closes that page. See `KioskShell` (`PopScope`, `_confirmExit`) and `_ExitDialog` in `lib/main.dart`. If the app is left alone, the idle return to the home page also closes the box.

## Bolder About headings
The small headings on the bird page (Status, Arrives, From, Starts migrating, Eating habit, Size, Weight, Breeding, Mating, Habitat and so on) are now extra bold and 1 px bigger: the three facts under the title went from 30 to 31 and the details card from 28 to 29; they were then made italic and one more pixel bigger (32 and 30) (`_FactsRow` and `_DetailsCard` in `lib/bird_widgets.dart`).

## Update: italic headings
The About headings are now italic as well, and 1 px bigger again: 32 px for the three facts under the name and 30 px in the details card, still extra bold.

## Update: making sure Back reaches the app
The first version sometimes did not show the box: Flutter tells Android "the app handles Back" only through a message sent when the page is first built, and if that arrives before the app has fully started it is ignored, so Android closed the app straight away. `KioskShell` (`lib/main.dart`) now sends `SystemNavigator.setFrameworkHandlesBack(true)` itself after the first frame, again 1.5 seconds later, and every time the app comes back to the front.

## Update: the Exit button in staff settings also asks
The "Exit application" button in the staff settings used to close the app at once. It now shows the same "Are you sure?" box first (`askToExit` in the new `lib/exit_dialog.dart`, used by `lib/settings.dart` and by the Back handling in `lib/main.dart`); the app closes only after Exit is chosen, and Stay leaves the settings open.
