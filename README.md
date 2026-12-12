# Nal Sarovar Visitor Kiosk

A Flutter app for a 55-inch portrait touchscreen (1080 × 1920), in English and
Gujarati. It shows a wetland map, birds by category, and a page for each bird.

## 1. What works today

| Feature | Status |
|---|---|
| Wetland map with moving reeds and "You are here" | Done (illustration, not real geography) |
| English / Gujarati switch | Done |
| Six category buttons | Done |
| Bird cards and bird information page | Done (7 birds) |
| Home button | Done (shows all birds again) |
| Bird photos | Not done (placeholder icons) |
| Bird call audio | Not done (button is disabled) |
| Search | Not done (shows "coming next") |

Tested on Chrome and on a Samsung Galaxy A50 (Android 11). Not yet tested on the
kiosk screen.

## 2. The screen, top to bottom

1. **Header:** Home button, title, language button.
2. **Map:** water, islands, reeds, boat route and starting point.
3. **Bird cards:** swipe up to see more; tap one to open its page.
4. **Categories:** All birds, Flamingos, Cranes, Pelicans, Ducks, Storks.
5. **Search bar.**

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
| `lib/main.dart` | Screen layout, buttons, bird page, colours |
| `lib/birds.dart` | Bird names, categories and descriptions |
| `lib/wetland_map.dart` | Map drawing and reed animation |
| `test/widget_test.dart` | Test for language, category and bird page |

## 6. Common changes

**Add a bird:** in `lib/birds.dart`, add an entry to the `birds` list:

```dart
Bird(
  Label('English name', 'ગુજરાતી નામ'),
  Category.ducks,
  Label('English description.', 'ગુજરાતી વર્ણન.'),
),
```

**Change the main colour:** edit `_green` near the top of `lib/main.dart`.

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
