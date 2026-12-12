# Detailed documentation index

## [README.md](README.md)

- **Covers:** what works and what is missing, the screen layout, tool versions,
  running in Chrome and on a phone, project files, common edits, problems met
  during setup and a launch checklist.
- **How it works:** it is the starting point for anyone new to the project.
- **Purpose:** set up and run the project without earlier conversations.
- **Interacts with:** summarises the feature documents below; update it when
  their behaviour or the setup changes.

## [docs/kiosk-home-screen.md](docs/kiosk-home-screen.md)

- **Covers:** the home screen and bird page, the files behind them, the design,
  the implementation steps and known limits.
- **How it works:** the app is drawn at 1080 × 1920 and scaled. The home screen
  keeps the chosen language and category; bird cards open a bird page; the map
  has an animated reed layer over a still land layer.
- **Purpose:** explain the visitor-facing feature so it can be extended with
  photos, audio and search.
- **Interacts with:** `lib/main.dart` reads data from `lib/birds.dart` and places
  `WetlandMap` from `lib/wetland_map.dart`. `test/widget_test.dart` checks the
  language switch, category filter and bird page.

## [docs/android-device-setup.md](docs/android-device-setup.md)

- **Covers:** phone setup steps and the NDK setting in the Android build file.
- **How it works:** `flutter run` builds a debug APK with Gradle, installs it over
  USB and stays connected for hot reload.
- **Purpose:** record why the project differs from Flutter's default NDK.
- **Interacts with:** `android/app/build.gradle.kts` affects Android builds only;
  Chrome builds do not use it.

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
