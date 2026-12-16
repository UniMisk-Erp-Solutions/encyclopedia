# Release build and stronger low-end mode

## Why
The app had been installed as a *debug* build (230 MB). A debug build runs slow, unoptimised code, so it takes much longer to start (the still launch picture stays up) and animations stutter. The app is now installed as a *release* build (about 36 MB), which runs compiled, optimised code. This is what should be given to the kiosk phones.

## Release build
Built from the offline scratch copy with `./gradlew.bat assembleRelease --offline -Ptarget-platform=android-arm64`; the file is `build/app/outputs/apk/release/app-release.apk`. It is signed with the debug key (as the project's `build.gradle.kts` already says), so it installs over the earlier builds without uninstalling.

## Low-end mode (`Kiosk.lite`)
Switched on at start (`isLowEnd` in `MainActivity.kt`) when the phone has about 4 GB of memory or less, is a "low RAM" device, or now **also when it has under 2 GB of free storage**. In this mode the app:
- draws no frosted-glass blur (`Frosted` in `lib/theme.dart`) and makes glass panels and the bird sheet nearly solid;
- skips big soft shadows (the menu pill) and the swaying reeds on the map (`lib/wetland_map.dart`), which redrew every frame;
- uses smaller pictures and builds fewer bird cards at a time;
- frees the loading animation's frames from memory once it has finished.

See also `docs/animated-loading-screen.md`.
