# Nal Sarovar Visitor Kiosk

A Flutter app for a 55-inch portrait touchscreen (1080 × 1920), in English and
Gujarati. It has a dark, earthy home screen with a sunset hero and a grid of
bird cards you can sort and filter, a page for each bird, search, and a wetland
map.

## 1. What works today

| Feature | Status |
|---|---|
| Home screen: sunset hero and bird card grid | Done (hero and birds are painted in code) |
| Sort A–Z / Z–A | Done |
| Filter by origin, season, migration status, habitat | Done |
| Favourite (heart) on each bird | Done (forgotten when the app closes) |
| Search by name | Done |
| Bird information page | Done (8 birds) |
| English / Gujarati switch | Done (header button and More tab) |
| Wetland map with moving reeds and "You are here" | Done, on the Map tab (illustration) |
| Bird photos | Not done (painted placeholders; photo slot ready) |
| Bird call audio | Not done (button is disabled) |

The first version was tested on Chrome and on a Samsung Galaxy A50 (Android 11).
The redesigned home screen has so far been checked only with `flutter test` and
rendered preview images, not yet on a phone or the kiosk screen.

## 2. The screen, top to bottom

1. **Hero:** sunset over the wetland, logo, language and search buttons, and
   "Discover Nal Sarovar".
2. **Bird sheet:** "Explore the Birds", Sort and Filter buttons, and a 2-column
   grid of bird cards. Scroll for more; tap a card to open its page.
3. **Bottom bar:** Home, Explore (all birds), Map, More (language, about).

See [docs/home-screen-redesign.md](docs/home-screen-redesign.md).

The app is designed at 1080 × 1920 and scaled to fit any screen. Phones are a
different shape, so they show thin black bars.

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
| `lib/main.dart` | App, scaling, tabs, home hero, Explore, Map, More, search |
| `lib/bird_widgets.dart` | Bird section, bird card, Filter sheet, bird page |
| `lib/birds.dart` | Birds, filter values and the sort/filter logic |
| `lib/art.dart` | Painted sunset, bird pictures, logo, binoculars icon |
| `lib/theme.dart` | Colours, fonts and the frosted-glass surfaces |
| `lib/kiosk_controller.dart` | Language, sort, filters, favourites, open tab |
| `lib/wetland_map.dart` | Map drawing and reed animation |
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
- [ ] Replace the illustrated map with the real layout.
- [ ] Build search.
- [ ] Bundle a Gujarati font (needed for offline use on web).
- [ ] Return to the home screen after a period of no touches.
- [ ] Lock the device so visitors cannot leave the app.
- [ ] Build and test a release version on the kiosk screen itself.
