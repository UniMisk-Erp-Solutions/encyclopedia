# Nal Sarovar Visitor Kiosk

A Flutter app for a 55-inch portrait touchscreen (1080 × 1920), in English and
Gujarati. It fills the whole screen with a sunset photo of the wetland that
stays fixed and blurs as you scroll, frosted-glass panels and buttons, a grid
of bird cards you can search, sort and filter, a details sheet for each bird
that slides up over the list, help, and a wetland map.

## 1. What works today

| Feature | Status |
|---|---|
| Full-screen home: fixed sunset photo that blurs on scroll, glass bird sheet | Done |
| Frosted-glass header, buttons and sheets (no bottom tab bar) | Done |
| Fonts: Lora, Playfair Display, Inter (Google Fonts) | Done (downloaded on first run with internet) |
| Guided tour (? button): blurs the app, highlights one part at a time with a slow, smooth glow, walks through search, sort, filter, opening a bird, swiping the sheet up, going back, scrolling and language (10 steps) | Done |
| Sort A–Z / Z–A (icon button) | Done |
| Filter by origin, season, migration status, habitat | Done |
| Search bar under the heading, with Sort and Filter beside it | Done |
| Bird details sheet: slides up to about 68 %, drag up for full screen, back returns to the list | Done (8 birds, with season, origin, habitat, about and a fun fact) |
| English / Gujarati switch | Done (header button) |
| Staged loading: the first 4 (2 columns) or 6 (3 columns) cards build first, the rest when a bird is opened, on scroll or after 3 s | Done |
| Returns to a clean home page after 10 minutes with no touches (closes sheets and the tour, clears search and filters) | Done |
| Staff settings: hold the logo 2 s, password (demo `12345`), choose 2 or 3 bird columns, Exit application | Done (choice resets when the app restarts) |
| Wetland map | Removed from the app for now (`lib/wetland_map.dart` kept, unused) |
| Bird photos on cards | Not done (painted placeholders; photo slot ready) |
| Bird call audio | Not done (player is shown faded) |
| Share button on the bird sheet | Not done (left out on purpose for a kiosk) |

The glass UI was tested on a Samsung Galaxy A50 (Android 11). The bird sheet
and search bar changes of 2026-12-14 pass `flutter analyze`; app testing is
done by the project owner. Not yet tested on the kiosk screen.

## 2. The screen, top to bottom

1. **Header (fixed):** logo, "Nal Sarovar / Bird Sanctuary", language (ગુ / EN)
   and Help (?) buttons. ? starts the guided tour. It frosts over when the list scrolls under it.
2. **Hero:** the sunset photo with "Discover Nal Sarovar". The photo never
   moves; it blurs as the list scrolls up over it.
3. **Bird list (glass):** "Explore the Birds", a search bar with round Sort
   and Filter icon buttons beside it, and a 2-column grid of bird cards.
4. **Bird details:** tapping a card slides a glass sheet up over the list.
   Drag it up for full screen; back (or dragging it down) returns to the list
   where you left it.
5. **Staff settings (hidden):** hold the bird logo for 2 seconds, enter the
   password, and choose 2 or 3 bird cards per row.

See [docs/glass-ui-photo-hero.md](docs/glass-ui-photo-hero.md) and
[docs/bird-sheet-and-search-bar.md](docs/bird-sheet-and-search-bar.md) and
[docs/guided-tour.md](docs/guided-tour.md) and
[docs/staff-settings-and-layout.md](docs/staff-settings-and-layout.md) and
[docs/search-focus-and-icon-buttons.md](docs/search-focus-and-icon-buttons.md).
Idle behaviour: [docs/idle-return-to-home.md](docs/idle-return-to-home.md).

Every screen is laid out 1080 units wide and its height follows the real
screen, so it fills phones and the kiosk with no black bars.

## 3. Setup on a Windows PC

| Tool | Version used | Notes |
|---|---|---|
| Git | 2.55.0 | |
| VS Code | with the **Flutter** extension by Dart Code | |
| Flutter | 3.50.3 stable (Dart 3.14.3) | Installed in `C:\Users\<you>\develop\flutter` |
| Android Studio | Rabbit 3 (2026.2.3) | Only needed for Android devices |
| Android SDK | API 36, Command-line Tools, Platform-Tools, Build-Tools, CMake | |
| Android NDK | 30.0.16248370 | See the note below |

Add `C:\Users\<you>\develop\flutter\bin` to your user **Path**, then open a new
PowerShell and check:

```powershell
flutter doctor
```

Official guides: [install Flutter](https://docs.flutter.dev/install/manual) and
[set up Android](https://docs.flutter.dev/platform-integration/android/setup).

**NDK note:** `android/app/build.gradle.kts` is set to NDK `30.0.16248370`
instead of Flutter's default (28.2). On another PC, install that NDK version or
change the line.

## 4. Run the app

Open the `nal_sarovar_kiosk` folder in VS Code, then open a terminal.

In Chrome:

```powershell
flutter run -d chrome
```

On an Android phone:

1. On the phone: **Settings → About phone → Software information**, tap
   **Build number** 7 times.
2. In **Developer options**, turn on **USB debugging**.
3. Connect a data USB cable, unlock the phone and tap **Allow**.
4. Run:

```powershell
flutter devices
```

```powershell
flutter run
```

While it runs: `r` applies your changes, `R` restarts the app, `q` quits.
The first Android build takes several minutes; later ones are faster.

## 5. Project files

| File | What it holds |
|---|---|
| `lib/main.dart` | App, full-screen scaling, fixed photo, header, home screen |
| `lib/bird_widgets.dart` | Bird section with search bar and 2/3-column grid, bird card, Filter and Help sheets, bird details sheet |
| `lib/birds.dart` | Birds, filter values and the sort/filter logic |
| `lib/art.dart` | Painted sunset, bird pictures, logo, binoculars icon |
| `lib/idle.dart` | The 10-minute idle timer that returns to the home page |
| `lib/settings.dart` | Hidden staff settings: logo hold, password, layout |
| `lib/guide.dart` | Guided tour: steps, highlight, glow, hints |
| `lib/theme.dart` | Colours, Google Fonts styles and the frosted-glass widgets |
| `assets/images/nal_sarovar_sunset.jpg` | The hero photo (logo removed) |
| `lib/kiosk_controller.dart` | Language, sort, filters, search text, layout |
| `lib/wetland_map.dart` | Map drawing and reed animation (not used at the moment) |
| `test/widget_test.dart` | Tests for filtering, sorting and the screens |

## 6. Common changes

**Add a bird:** in `lib/birds.dart`, copy one entry in the `birds` list and
change its names, scientific name, status, origins, seasons, habitats,
description and `look` (the colours and shape of its painted picture).

**Add a real photo:** put it in `assets/birds/`, list that folder under
`assets:` in `pubspec.yaml`, and set `photo: 'assets/birds/name.jpg'` on the
bird.

**Change colours:** edit `Kiosk` in `lib/theme.dart`.

**Move the reeds:** edit the `_clumps` list in `lib/wetland_map.dart`. Each pair
is a position from 0 to 1 (across, down).

After changes, check the code and run the test:

```powershell
flutter analyze
```

```powershell
flutter test
```

## 7. Problems we hit, and the fixes

| Problem | Cause | Fix |
|---|---|---|
| `flutter --version` hangs with no output | Flutter folder was not writable | Keep Flutter inside your own user folder |
| `flutter` is not recognized | Path is missing or the window is old | Fix Path, open a new PowerShell |
| Phone shows "not authorized" | USB debugging not allowed yet | Unlock the phone and tap **Allow** |
| Phone missing from `flutter devices` | Connection dropped | Reconnect the cable and run it again |
| Build fails: `did not install NDK` | Required NDK version not installed | See the NDK note in section 3 |

## 8. Before the kiosk goes live

- [ ] Confirm the kiosk hardware (Android or Windows PC).
- [ ] Have the Gujarati text and bird facts checked.
- [ ] Add real bird photos and call recordings that you are allowed to use.
- [ ] Replace the illustrated map with the real layout, and decide where it
  appears in the app again.
- [ ] Change the demo staff password (`12345`) and save the layout choice.
- [ ] Bundle the Lora, Playfair Display, Inter and a Gujarati font in the app so
  the kiosk never needs internet for fonts.
- [ ] Use a larger copy of the sunset photo (the current one is 895 × 1120).
- [ ] Lock the device so visitors cannot leave the app.
- [ ] Build and test a release version on the kiosk screen itself.
