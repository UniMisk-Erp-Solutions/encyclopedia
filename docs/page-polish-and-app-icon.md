# Mating text, About heading, solid half sheet and app icon

## Changes
- **Mating season text:** the note "(exact timing not documented in checked sources)" and its Gujarati version are removed from the 15 birds that had it (`tool/details.json`). Only the mating information is left. The app data, the PDFs (`tool/pdf_data.json`) and the Excel sheet were regenerated.
- **About heading:** now Lora italic, bold, 67 px (was regular, 66 px). `Kiosk.serif` got an optional `style` for this (`lib/theme.dart`, `lib/bird_widgets.dart`).
- **Bird sheet at half height:** the glass is kept (blur stays) but the colour is already 90% solid at the half-open position, rising to fully solid when pulled up, so the page behind no longer shows through (`_BirdSheetState`).
- **App icon:** the supplied turquoise photo of the "Nal Sarovar" flamingo sign, set as the launcher icon in `android/app/src/main/res/mipmap-*/ic_launcher.png` (48 to 192 px). The picture is wider than tall, so the top and bottom are extended with its own edge colours to make a square.

## Update: new icon and app name
The launcher icon is now the supplied flamingo-on-sun picture (dark olive bird on a soft orange circle, ivory background), 1024 px scaled to 48-192 px; the bird is centred in the picture. The name shown under the icon is now "Nal Sarovar" (`android:label` in `android/app/src/main/AndroidManifest.xml`), instead of `nal_sarovar_kiosk`.

## Update: launch screen, sheet see-through, back button space
- **Launch screen:** the supplied "Nal Sarovar Bird Sanctuary" picture (`android/app/src/main/res/drawable-nodpi/launch_image.jpg`) is the window background while the app starts, in both the light and dark phone modes, instead of a black or white screen (`drawable/launch_background.xml`, `drawable-v21/`, `values/colors.xml`, `values-night/styles.xml`). It covers the whole screen (the picture was extended at the top and bottom to a tall phone shape, 756 x 1638 px, and is stretched to fit). On Android 12 and newer the system first shows the app icon on its own splash, then this picture.
- **Bird sheet:** the glass at half height is now 75% solid (was fully clear before, 90% last time), so a little of the page behind still shows. It becomes fully solid when pulled up.
- **Back button:** the bird page content starts lower (225 px instead of 150 px), leaving clear space between the back button and the status pill.

## Update: sharper full-screen launch picture
The launch picture is now drawn fresh at 1080 x 2400 px (a phone-shaped screen) in the same design as the supplied one: soft cream background, warm glow, the Nal Sarovar flamingo logo in dark olive and "BIRD SANCTUARY" in spaced capitals, all centred. The small supplied picture (268 x 356 px) would have looked blurry and stretched, so the design was rebuilt from the sharp logo in `assets/logos/nal_sarovar_dark.png`. It fills the screen with no distortion (`drawable-nodpi/launch_image.jpg`).
