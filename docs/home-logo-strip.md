# Logo strip on the home screen

## Purpose
Three small logos across the very top of the home screen, above the "Nal Sarovar Bird Sanctuary" bar: the Forest Department (Govt. of Gujarat) emblem on the left, the Nal Sarovar flamingo logo in the middle and the Ramsar Convention on Wetlands logo on the right.

## Technical details
- `_Header` in `lib/main.dart` now holds a `Row` of the three logos (`MainAxisAlignment.spaceBetween`, 88 px high) above the existing bar with the bird icon, name, language and Help buttons. The strip fades away with the rest of the header when the list scrolls.
- Pictures are in `assets/logos/` (declared in `pubspec.yaml`): `forest_dept.png`, `ramsar.png`, and the flamingo logo in two colours: `nal_sarovar_dark.png` (dark forest olive #1E261B, used in the light theme) and `nal_sarovar_white.png` (used in the dark theme so it stays visible). They were made from the supplied logo files, resized to small PNGs; the dark one is the white logo recoloured with its transparency kept.
