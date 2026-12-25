# Byteosaurus web build

**Purpose:** Run the Nal Sarovar bird encyclopedia UI as a website under the Byteosaurus domain.

**Source:** branch `salomi/features/updated-ui` of UniMisk-Erp-Solutions/encyclopedia (copied without git history).

**Changes from the kiosk project**
- Package renamed `nal_sarovar_kiosk` -> `byteosaurus` (pubspec, tests, web files).
- `web/index.html` title, description and `web/manifest.json` description set for Byteosaurus.
- Kiosk-only features removed: staff settings (hold the logo, password, column choice, light/dark theme switch), the Exit application dialog and Back-button handling, and the 10-minute idle reset. Files `settings.dart`, `idle.dart` and `exit_dialog.dart` were deleted.
- Tests for staff settings and the idle reset were removed; the main widget test was updated for the current UI (filter sheet scrolling, sheet animations, scrolling back to the top before Help).
- Responsive layout in `lib/main.dart`: phones (up to 650 px) use the 1080-unit kiosk canvas with 2 columns; larger windows use a fixed 0.6 scale canvas, up to 1200 px wide and centred over a blurred sunset photo, with 3 or 4 bird columns. Bird and filter sheets widen to at most 1500 canvas units on desktop. The pinned Explore bar blur is clipped to the bar.

**Build and run**
1. `flutter pub get` (Windows needs Developer Mode on for plugin symlinks).
2. `flutter build web --release` -> output in `build/web`.
3. Serve `build/web` from any static host and point the Byteosaurus domain at it.

**Smooth on slow PCs (`lib/perf_guard.dart`)**
- After the loading picture, the app watches frame times. If 4 in 10 of the last frames take over 40 ms, it switches to low graphics (`Kiosk.lite`: no blur, smaller image cache) and rebuilds at once.
- Address options: `?graphics=low` starts in low graphics; `?graphics=high` never switches.
- The loading picture is drawn at one scale and centred, so it is not stretched on wide windows.

**Download Bird Card (web)**
- On the web the kiosk's "Scan to Download" QR code is replaced by a "Download Bird Card" card (`_DownloadCard` in `lib/bird_widgets.dart`) with a Download PDF button (Google Drive direct-download link) and a Copy link button. The QR card is still used on Android/kiosk builds.
- `lib/open_url*.dart` opens links in a new tab (web only; a no-op elsewhere).

**Bird sheet on desktop:** on wide windows (canvas wider than 1300 units) the bird sheet opens to 92% of the height (phones: 68%), is fully solid (no see-through to the blurred cards) and the page behind is dimmed more (60%). See `_wideCanvas` / `_sheetStartWide` in `lib/bird_widgets.dart`.

**Bigger text on phones:** the phone canvas is now 820 units wide (was 1080), so text is about 30% larger on a phone (`_canvasWidth` in `lib/main.dart`). To fit, the bird sheet header scales down on a narrow canvas (smaller picture and name, the Arrives / Comes From / Distance facts stacked in a column), and filter chip labels shrink with an ellipsis. Tests now load the bundled fonts and wait for sheet animations.

**Light / dark theme button:** removing the staff settings had also removed the theme switch. It is back as a sun/moon button in the header (key `theme-toggle`, `lib/main.dart`) and as a "Light mode / Dark mode" row in the three-dots menu (`lib/bird_widgets.dart`). On the web the choice is saved in the browser (`lib/theme_store*.dart`, localStorage key `byteosaurus-theme`); on a first visit it follows the computer's light/dark setting.

**Staff settings restored (same as Salomi's version):** pressing and holding the Forest Department logo (top left) for 1.5 seconds asks for the staff password (`staffPassword` in `lib/settings.dart`, demo value `578319`), then opens Settings with Bird layout (2 or 3 columns) and Theme (Dark / Light). The "Exit application" button is hidden on the web, because a web page cannot close itself (`!kIsWeb` in `lib/settings.dart`). The automatic column count now only changes when the window size changes, so a staff choice is kept. The public sun/moon header button and the menu row were removed at the owner's request, so the theme is changed only here.

**Powered by link:** "POWERED BY BYTEOSAURUS" in the footer (`PoweredBy` in `lib/theme.dart`, key `powered-by-link`) is underlined and opens https://www.byteosaurus.com/ in a new tab on the web.

**Bird card PDF in the website's look:** "Download PDF" on a bird's page builds the card from the bird's own data (`lib/bird_card_html.dart`) in the same look as the bird page on the website: the dark sheet starting directly with the status pill, name, scientific name and picture (no logo header), the Arrives / Comes From / Distance card, About, the detail cards with their icons and Fun Facts. It uses the website's fonts and colours and follows the current light or dark theme. English comes first, then Gujarati. The button opens a new tab (`lib/open_html*.dart`) whose script draws each language into one image and writes a real PDF file itself (one tall page per language, JPEG at 2x, no print window), then downloads it as "<Bird name> - Bird Information Card.pdf" (a "Download PDF" button stays on that tab, and a "Print" button is the fallback). This does not depend on the phone's print settings, which ignore the page size and cut the card into many Letter pages. The footer "POWERED BY BYTEOSAURUS" is a link annotation to https://www.byteosaurus.com/ placed over the footer text in each page. The text in this PDF is part of the picture, so it cannot be selected or searched. "Copy link" still copies the old Drive PDF link and shows only for birds that have one; both buttons are full width so the labels fit on a phone.


**Bird call sound on the web:** the "Listen to its call" button used a native Android player (`kiosk/audio` channel), which does not exist in a browser, so no bird made a sound. On the web `lib/bird_audio.dart` now plays the clip with a browser audio element (`lib/audio_clip*.dart`, clip URL `assets/assets/audio/N.mp3`). One call plays at a time, tapping again stops it, and closing the bird page stops it. 59 of the 60 birds have a clip; bird 50 has no audio file in the project, so it has no play button.

**Solid sheets and full bird names:** the bird page, the three-dot menu and the sheets opened with `showGlassSheet` (filter, staff settings, messages) now have a solid background in the theme's sheet colour, so the page behind no longer shows through, and the page around them is darker. On the bird cards the name and scientific name use a smaller size when they are long (`fitFontSize` in `lib/bird_widgets.dart`), so they are not cut with "..." or split in the middle of a word; a long scientific name may use two lines. The bird picture sits a little higher and smaller, so the text covers less of it. A test checks all 60 names in both languages.

**Filter button label:** the button at the bottom of the filter sheet says "Show birds" (Gujarati "પક્ષી બતાવો") without the number of matching birds, at the owner's request.
