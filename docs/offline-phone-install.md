# Change: Offline build and phone install of the redesign (2026-12-14)

## Purpose

Record how the dark home-screen redesign
([home-screen-redesign.md](home-screen-redesign.md)) was built and installed on
the Samsung Galaxy A50, even though this PC no longer has the tool versions the
project asks for, and what to fix before the next build.

![The redesign running on the phone](images/phone-home.png)

## Result

- Debug APK built and installed on the Galaxy A50 (SM-A505F, serial
  `RZ8M62GMQNX`), package `com.example.nal_sarovar_kiosk`.
- The app started without errors in the log, and a phone screenshot shows the
  new home screen with Gujarati rendering on the language button.
- The black bars above and below are expected: the app keeps its 1080 × 1920
  shape and the phone is taller.

## What was missing on this PC

| Project asks for | Where | Found on this PC |
|---|---|---|
| Flutter 3.50.3 / Dart 3.14.3 | `pubspec.yaml` `sdk: ^3.14.3` | Flutter 3.47.9 / Dart 3.13.7 in `C:\src\flutter` |
| Gradle 9.5.0 | `android/gradle/wrapper/gradle-wrapper.properties` | 9.3.1 (9.5.0 only a 0-byte partial download) |
| Android Gradle Plugin 9.3.1 | `android/settings.gradle.kts` | 9.1.0 (plugin marker cached) |
| Kotlin plugin 2.4.20 | `android/settings.gradle.kts` | 2.4.0 |
| NDK 30.0.16248370 | `android/app/build.gradle.kts` | 28.2.13676358 only |

No downloads were made: the build used only what was already cached.

## Implementation steps

1. Copied `lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml` and the
   tracked `android/` files to a scratch folder outside the project.
2. In the copy only, changed: `sdk: ^3.13.0`; Gradle wrapper to 9.3.1; Android
   Gradle Plugin to 9.1.0; Kotlin plugin to 2.4.0; `ndkVersion` to
   `28.2.13676358`.
3. `flutter pub get --offline`, then `flutter build apk --debug` once to
   generate `local.properties` (its Gradle step failed trying to download 9.5.0).
4. Built with `gradlew.bat assembleDebug --offline` (2 min 34 s).
5. `adb install -r` failed with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: the old app
   on the phone was signed with a different debug key. With the owner's
   approval, ran `adb uninstall com.example.nal_sarovar_kiosk`, then
   `adb install`. The app keeps no saved data, so nothing was lost.
6. Launched it with `adb shell monkey -p com.example.nal_sarovar_kiosk 1` and
   took a screenshot with `adb exec-out screencap -p`.

The project's own `pubspec.yaml` and Android build files were **not** changed.

## To build in the project folder again

Either:

- **Restore the tools** (needs internet): install Flutter 3.50.3 and put its
  `bin` on Path, let Gradle download 9.5.0 and the plugins, and install NDK
  30.0.16248370 with the SDK Manager (or set `ndkVersion` to the installed
  28.2.13676358); or
- **Match the project to this PC**: make the same version changes as step 2 in
  the real project files. That is a deliberate downgrade and was not done
  without asking.

## Limits

- This is a debug build (large, about 160 MB, slower). A signed release build
  for the kiosk is still to do.
- Because the debug key differs between installs, switching PCs again will need
  another uninstall. A shared release keystore would avoid that.
- Only the home screen was checked on the phone; the Filter sheet, bird page,
  search and tabs were checked in automated tests, not by hand on the device.

> **Update 2026-12-14 (later):** the glass UI
> ([glass-ui-photo-hero.md](glass-ui-photo-hero.md)) was built the same way
> (`gradlew.bat assembleDebug --offline`, 1 min 36 s) and installed with
> `adb install -r`; no uninstall was needed this time.
