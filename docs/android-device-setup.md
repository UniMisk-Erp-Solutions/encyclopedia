# Change: Running the app on an Android phone

## Purpose

Lets the kiosk app be built, installed and tried on a real Android phone.

## Code change

`android/app/build.gradle.kts`:

```kotlin
ndkVersion = "30.0.16248370"   // was: flutter.ndkVersion
```

The first build failed with `Android sdkmanager did not install NDK
28.2.13676358`. Using the NDK already installed on the PC (30) fixed it without
another download.

## Implementation steps

1. Installed Android Studio with API 36, Command-line Tools, CMake and NDK.
2. Ran `flutter doctor`, which reported no issues.
3. Turned on USB debugging on the phone and allowed the PC.
4. Changed the NDK version as shown above.
5. Ran `flutter run -d <device-id>`. The app built, installed and started on a
   Samsung Galaxy A50 (Android 11).

## Limits

- The app's appearance on the phone has not been checked by screenshot.
- Another PC needs NDK 30.0.16248370, or the line must be changed.
- Only a debug build has been made. A release build for the kiosk is still to do.

> **Update 2026-12-14:** NDK 30 is no longer on this PC (only 28.2.13676358).
> See [offline-phone-install.md](offline-phone-install.md) for how the redesign
> was built and installed anyway.
