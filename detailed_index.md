# Detailed documentation index

## [README.md](README.md)

- **Covers:** what works and what is missing (now including Sort, Filter,
  favourites and search), the screen layout, tool versions,
  running in Chrome and on a phone, project files, common edits, problems met
  during setup and a launch checklist.
- **How it works:** it is the starting point for anyone new to the project.
- **Purpose:** set up and run the project without earlier conversations.
- **Interacts with:** summarises the feature documents below; update it when
  their behaviour or the setup changes.

## [docs/home-screen-redesign.md](docs/home-screen-redesign.md)

- **Covers:** the dark, earthy redesign of the home screen built from the
  mock-up: the painted sunset hero, the bird sheet with Sort and Filter instead
  of "View all", the bird cards, the Filter sheet, the bird page, search and the
  four bottom tabs. It lists the files, colours, fonts, filter rules, the
  implementation steps, preview images and known limits.
- **How it works:** `KioskShell` creates one `KioskController` that holds the
  language, sort order, filters, favourites and open tab; every screen rebuilds
  from it. `visibleBirds()` in `lib/birds.dart` filters birds with
  `BirdFilter` (OR within a group, AND across groups; "All year" birds count in
  every season) and sorts them A–Z or Z–A. The Filter sheet edits a copy and
  applies it on "Show N birds". Pictures are painted by `lib/art.dart` until a
  bird gets a `photo` asset. The app is still drawn on a 1080 × 1920 canvas,
  now with `MediaQuery` set to that size so sheets fit the canvas.
- **Purpose:** give visitors a calmer, photo-style first screen and a quick way
  to narrow the bird list by where birds come from, when they visit, whether
  they migrate and where they live.
- **Interacts with:** `lib/main.dart` (shell, tabs, hero, search),
  `lib/bird_widgets.dart` (cards, Filter sheet, bird page), `lib/birds.dart`
  (data and filter logic), `lib/theme.dart`, `lib/art.dart`,
  `lib/kiosk_controller.dart`, and `lib/wetland_map.dart`, which is now
  shown on the Map tab. It replaces the layout in
  `docs/kiosk-home-screen.md`. `test/widget_test.dart` covers the filter
  rules, sorting, the Filter sheet, the bird page, language, the Map tab and
  search. The README's feature table, screen layout, file list and "Add a
  bird" steps were updated to match. It also records that the checks ran on
  an older local Flutter (3.47.9) against a scratch copy, because Flutter
  3.50.3 is not installed on this PC.

## [docs/kiosk-home-screen.md](docs/kiosk-home-screen.md)

- **Status:** replaced on 2026-12-14 by `docs/home-screen-redesign.md`; kept as
  history.

- **Covers:** the home screen and bird page, the files behind them, the design,
  the implementation steps and known limits.
- **How it works:** the app is drawn at 1080 × 1920 and scaled. The home screen
  keeps the chosen language and category; bird cards open a bird page; the map
  has an animated reed layer over a still land layer.
- **Purpose:** explain the visitor-facing feature so it can be extended with
  photos, audio and search.
- **Interacts with:** described the first `lib/main.dart` and the old
  `Category` data in `lib/birds.dart`, both since replaced. `WetlandMap` from
  `lib/wetland_map.dart` is unchanged and now sits on the Map tab.

## [docs/android-device-setup.md](docs/android-device-setup.md)

- **Covers:** phone setup steps and the NDK setting in the Android build file.
- **How it works:** `flutter run` builds a debug APK with Gradle, installs it over
  USB and stays connected for hot reload.
- **Purpose:** record why the project differs from Flutter's default NDK.
- **Note:** NDK 30 is no longer installed on this PC (only 28.2); see
  `docs/offline-phone-install.md`.
- **Interacts with:** `android/app/build.gradle.kts` affects Android builds only;
  Chrome builds do not use it.

## [docs/offline-phone-install.md](docs/offline-phone-install.md)

- **Covers:** the 2026-12-14 debug build and install of the home-screen
  redesign on the Samsung Galaxy A50: which tool versions the project asks for
  versus what this PC has, the exact steps, the signature error and the
  uninstall that fixed it, a phone screenshot, and the two ways to make the
  project folder build again.
- **How it works:** the project needs Flutter 3.50.3, Gradle 9.5.0, Android
  Gradle Plugin 9.3.1, Kotlin 2.4.20 and NDK 30, none of which are on this PC.
  A scratch copy with those versions lowered to the cached ones (Flutter
  3.47.9, Gradle 9.3.1, plugin 9.1.0, Kotlin 2.4.0, NDK 28.2) was built with
  `gradlew.bat assembleDebug --offline` and installed with `adb`.
- **Purpose:** explain why the phone runs a build the project folder cannot
  currently reproduce, so the tool gap is fixed before the next release.
- **Interacts with:** builds the code described in
  `docs/home-screen-redesign.md`; follows on from `docs/android-device-setup.md`,
  whose NDK 30 setting no longer matches this PC; relates to
  `android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties`,
  `android/app/build.gradle.kts` and `pubspec.yaml`, which were left unchanged.

## [docs/github-repository.md](docs/github-repository.md)

- **Covers:** the GitHub repository, what is and is not committed, setup steps
  and the commands for later changes.
- **How it works:** the `nal_sarovar_kiosk` folder is the repository root and
  `main` is pushed to GitHub. Flutter's `.gitignore` files leave out build output
  and local settings.
- **Purpose:** history and an off-PC copy of the project.
- **Interacts with:** holds every other file described here; it does not affect
  how the app builds or runs.

## [CLAUDE.md](CLAUDE.md)

- **Covers:** the mandatory documentation rule.
- **How it works:** Claude Code reads it when working in this folder.
- **Purpose:** keep documentation current without reminders.
- **Interacts with:** requires `docs/`, `docs/index.md` and this file to be updated
  together.

## [docs/index.md](docs/index.md)

- **Covers:** a one-line summary of each document.
- **Purpose:** quick navigation. It must be updated together with this file.
