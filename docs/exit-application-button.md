# Feature: Exit application button in staff settings

## Purpose

Staff need a way to close the kiosk app. On a kiosk the app fills the
screen, so there is otherwise nothing visitors or staff can tap to leave it.
The button sits in the password-protected staff settings, so visitors cannot
use it.

## What it looks like

At the bottom of the Settings sheet (hold the logo for 2 seconds, enter the
password), below **Done**: an outlined button with a soft red border and
text, an exit icon, and the label **Exit application** (Gujarati: એપ્લિકેશન
બંધ કરો). It has the key `exit-app`.

Tapping it closes the app straight away. There is no extra "are you sure"
step, because staff have already entered the password to get there.

## How it works

`lib/settings.dart` has a function `exitApplication()`:

- **Android:** `SystemNavigator.pop()` closes the app's screen, like pressing
  Back on the home screen. The app starts from the beginning the next time
  it is opened, so the 2- or 3-column choice goes back to 2 columns.
- **Other platforms (for example a Windows kiosk PC):**
  `ServicesBinding.instance.exitApplication(AppExitType.required)` ends the
  program.

## Limits

- The kiosk's Android system bars and Home button still work. To stop anyone
  leaving or reopening the app by other means, lock the device (for example
  with Android's screen pinning or kiosk mode). Exiting then needs that
  lock to be released too.
- On iOS, apps are not allowed to close themselves, so the button would do
  nothing there. This app is built for Android and desktop.

## Files

| File | Change |
|---|---|
| `lib/settings.dart` | `exitApplication()`, the `exit-app` button and a soft red colour constant |
| `test/widget_test.dart` | Checks that the Exit button is in the settings sheet (without tapping it, since that would close the test app) |

## Testing

- `flutter analyze`: no issues.
- Built offline and installed on the Galaxy A50; the owner tests the app.
