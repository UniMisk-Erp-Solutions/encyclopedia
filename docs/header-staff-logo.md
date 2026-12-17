# Home header: staff settings behind the Forest Department logo

## Change
- The bird line-art logo and the "Nal Sarovar / Bird Sanctuary" text that sat on the left of the second header row are removed. That row now holds only the language button and the help (?) button, on the right (`_Header` in `lib/main.dart`).
- The Forest Department logo (top left) now opens the hidden staff settings when it is **held for 2 seconds** (before, the bird logo was held). A normal tap does nothing, so visitors do not notice it, and the settings are still behind the staff password (`StaffHold` and `openStaffSettings` in `lib/settings.dart`). The wrong/right password flow, layout choice and Exit button are unchanged.
- `test/widget_test.dart` holds the logo for 2 seconds.

