# Search above the keyboard, and the Greater Flamingo voice

## Greater Flamingo voice
`Voice/5. Greater Flamingo.mp3` was copied to `assets/audio/5.mp3` and linked on bird 5 in `lib/birds_data.dart` (`audio: 'assets/audio/5.mp3'`), so the bird page now has its play button. `tool/gen.py` links audio by file name, so regenerating the data keeps it. Note: in the Voice folder this file is byte-for-byte the same as `6. Lesser Flamingo.mp3`, and the app's current Lesser Flamingo clip (`assets/audio/6.mp3`) is a different recording.

## Search on the home page
- **Above the keyboard.** Touching the search box now scrolls the list until the "Explore the Birds" bar is pinned at the top of the screen, above the keyboard, with the results underneath (`_onSearchFocused`, `_scrollToSearch` in `HomeTab`, `lib/main.dart`; the box reports a touch through `KioskController.searchFocused`).
- **New search text.** Each time the text changes, the list scrolls back to that same position, so the first results are always under the bar, even if the visitor had scrolled far down the list first.
- **Few results.** While the keyboard is open the bird sheet is made as tall as the visible area, so the list can always scroll up to the pinned position even with only one or two results.

## Update: the page no longer jumps when the keyboard closes
The first version made the bird sheet only as tall as the visible area while the keyboard was open. When the keyboard closed (for example after pressing the search key on it) the sheet shrank, the list had nothing left to scroll, and the page jumped back to the top, away from the results, so searching again started from the wrong place. The sheet's minimum height is now always one screen plus 160 (`HomeTab` in `lib/main.dart`), whatever the keyboard does. The list can always scroll until the Explore bar is at the top, and it stays there, with the results under it, when the keyboard opens or closes.

## Update: the search box can be used any number of times
After one search the box could not be typed into again. The cause was the old "may only take focus when touched" switch on the search box's focus node (`canRequestFocus`): Flutter's own text field sets that switch back on every time it rebuilds, so the two fought, and a touch on the bar's edges could unfocus the box and then fail to focus it again. That switch is gone. The box now uses a normal focus node marked `skipTraversal` (`_SearchFieldState` in `lib/bird_widgets.dart`), which keeps Flutter from picking the box by itself (the keyboard opening on its own when a sheet closes) but lets any touch focus it, as often as the visitor likes.
