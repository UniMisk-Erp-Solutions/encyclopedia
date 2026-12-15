# Light theme

## Purpose
A second, bright theme (warm ivory, deep olive text, sunlit-water hero photo) that staff can switch to, with the dark theme kept as the default. Nothing else changes: same buttons, same features.

## Technical details
- **Setting:** staff settings (hold the logo for 2 s, password) has a new "Theme" section with Dark and Light cards (keys `theme-dark`, `theme-light`). It takes effect at once and, like the column setting, is not saved after the app restarts.
- **Palette (`lib/theme.dart`):** `Kiosk` colours are now getters that follow `Kiosk.light`. Light: background and sheet `#F7F5EE`, main text and icons `#1E261B` (`cream`), secondary text `#5A6555`, hero subtitle `#384234`, inactive `#6E7869`. "Cream" buttons become deep olive with ivory text. `Kiosk.edge(alpha)` gives lines and soft fills (white on dark, olive on light). Text over bird photos uses `Kiosk.onPhoto`, which stays cream in both themes.
- **Glass:** on light the frosted glass is whiter and has an olive edge so it shows on ivory.
- **Hero photo:** `assets/images/nal_sarovar_light.jpg` (sunlit golden-hour lake). The bird cards stay dark green tiles; on the bird page the glow behind the bird is ivory in the light theme.
- **Switching:** `KioskController.setLight` sets `Kiosk.light`. `KioskApp` then rebuilds every element (including open sheets) and changes the status-bar icon colour and Material brightness.

## Steps to adjust
Edit the colours in `Kiosk` (`lib/theme.dart`). Any new colour that must change with the theme should be a getter there, not a constant.

## Refinements
- "Discover" on the home page is deep green (`Kiosk.discover`) in the light theme.
- Bird pictures (cards, bird page, tip card) sit on a soft white-to-sage glow instead of dark green, so they blend with the ivory theme.
- Buttons (Sort, Filter, round buttons) have a light-green transparent tint in the light theme (`Glass(mint: true)`).
- Detail-card headings ("Starts migrating", "Eating habit" ... "World population") are bold (w700).

- Later tweaks: "Discover" is white; the button green is lighter; the Explore sheet is more see-through with a bright glass edge.
