# Detailed documentation index

## [README.md](README.md)

- **Covers:** what works and what is missing (now including the glass UI,
  Google Fonts, Help, Sort, Filter, favourites and search), the screen layout, tool versions,
  running in Chrome and on a phone, project files, common edits, problems met
  during setup and a launch checklist.
- **How it works:** it is the starting point for anyone new to the project.
- **Purpose:** set up and run the project without earlier conversations.
- **Interacts with:** summarises the feature documents below; update it when
  their behaviour or the setup changes.

## [docs/staged-loading-and-smooth-rendering.md](docs/staged-loading-and-smooth-rendering.md)

- **Covers:** how the home page loads in stages (first two rows of cards, then
  the rest), what triggers the rest, the cheaper backdrop blur and cached
  layers, files, limits and testing.
- **How it works:** `KioskController.stagedBirds` returns the first
  `columns × 2` birds until `loadRest()` runs. `loadRest()` is called by the
  scroll listener in `HomeTab`, by `loadRestSoon()` when a bird sheet opens,
  by search, filter, sort and the tour, or by a 3-second timer. New cards fade
  in (`_FadeIn`). The idle reset restarts the staging. The backdrop photo
  blurs in steps of 2 inside a `RepaintBoundary`, decoded at 1080 wide; card
  pictures sit in `RepaintBoundary` widgets.
- **Purpose:** quick first paint and smooth scrolling on a kiosk tablet that
  runs everything on the device.
- **Interacts with:** `lib/kiosk_controller.dart`, `lib/bird_widgets.dart`,
  `lib/main.dart`, `lib/guide.dart`, `docs/idle-return-to-home.md` and
  `test/widget_test.dart`.

## [docs/idle-return-to-home.md](docs/idle-return-to-home.md)

- **Covers:** the 10-minute inactivity reset: what is closed or cleared and
  what is kept (language and column choice), what counts as activity, how
  it works, files, testing, and how to try it with a shorter time.
- **How it works:** `IdleReset` (`lib/idle.dart`) records the time of every
  pointer event and of every controller change, and a timer checks it after
  the timeout (also when the app returns to the foreground). On idle,
  `_goHome()` in `lib/main.dart` ends the tour, hides the keyboard, pops
  every route down to the home page and calls
  `KioskController.resetToHome()`; `HomeTab` then scrolls to the top and
  the search box empties.
- **Purpose:** leave the kiosk ready for the next visitor.
- **Interacts with:** `lib/main.dart`, `lib/idle.dart`,
  `lib/kiosk_controller.dart`, `lib/guide.dart` (ends the tour, provides
  the navigator key), `lib/bird_widgets.dart` (search box) and
  `test/widget_test.dart`.

## [docs/exit-application-button.md](docs/exit-application-button.md)

- **Covers:** the Exit application button in the staff settings sheet: where
  it is, what it does on Android and on desktop, its limits (no confirmation
  step, device lock-down is separate, iOS cannot close apps) and testing.
- **How it works:** `exitApplication()` in `lib/settings.dart` calls
  `SystemNavigator.pop()` on Android and
  `ServicesBinding.instance.exitApplication` elsewhere. The button
  (`exit-app`) is an outlined soft-red `OutlinedButton.icon` under Done.
- **Purpose:** give staff a way to close the kiosk app, behind the staff
  password.
- **Interacts with:** `lib/settings.dart`, `test/widget_test.dart`. It adds
  to the sheet described in `docs/staff-settings-and-layout.md`.

## [docs/bird-sheet-polish.md](docs/bird-sheet-polish.md)

- **Covers:** four visual fixes in the bird detail sheet: the audio player's
  caption removed; why long common names were clipped (a 2-line limit with
  a tight 1.1 line height) and the fix; the About text changed to Inter
  Light; and the Fun Facts thumbnail resized and inset so it stays inside
  the card border. Also the bird picture now fades into the glass card at
  its top and bottom (`ShaderMask`) instead of ending in a hard edge.
- **How it works:** `_BirdCall` no longer has a caption or a controller.
  The name `Text` has no `maxLines` and uses `Kiosk.serif(92, height:
  1.2)`. The About text uses `Kiosk.sans(42, weight: FontWeight.w300)`. The
  `_FunFact` thumbnail is a 200 × 168 `Container` with margins and a
  40-radius `ClipRRect`.
- **Purpose:** clean up the bird page.
- **Interacts with:** `lib/bird_widgets.dart` only. It refines the sheet
  described in `docs/bird-sheet-and-search-bar.md`.

## [docs/search-focus-and-icon-buttons.md](docs/search-focus-and-icon-buttons.md)

- **Covers:** why the search bar took focus by itself (Flutter gives focus
  back to a page's last focused field when a sheet closes) and how it was
  fixed. Also covers removing the bird count, the icon-only Sort and Filter
  buttons with their state cues, removing the like (heart) buttons
  everywhere (cards, bird sheet, controller, tour, Help), files and
  testing.
- **How it works:** `_SearchField` owns a `FocusNode` that starts with
  `canRequestFocus: false`. A `Listener` on the bar allows focus on pointer
  down, and losing focus turns it off again, so only a real touch focuses
  the field. Sort is a `GlassCircle` whose `sort_by_alpha` icon rotates
  180° for Z–A. Filter is a `GlassCircle` with `tune` and a count badge.
  The guide's `firstHeart` step is gone, and `birdClosed` / `next` fall
  back to the bird-list step.
- **Purpose:** stop the keyboard opening unexpectedly and simplify the
  controls.
- **Interacts with:** `lib/bird_widgets.dart`, `lib/kiosk_controller.dart`,
  `lib/guide.dart` and `test/widget_test.dart`. It updates
  `docs/guided-tour.md` and `docs/staff-settings-and-layout.md`.

## [docs/staff-settings-and-layout.md](docs/staff-settings-and-layout.md)

- **Covers:** the hidden staff settings (2-second logo hold; first 5 seconds, shortened on request, password
  sheet, settings sheet), the 2- or 3-column bird layout and compact cards,
  removing Explore on Map and the map page, and the fix for the guided
  tour's swipe-up step. It includes files, testing and limits (demo
  password kept in code; layout not saved across restarts).
- **How it works:** `StaffHold` in `lib/settings.dart` starts a 2-second
  timer on pointer down over the header logo and opens
  `openStaffSettings`. That shows a glass password sheet (checked against
  `staffPassword`) and then a settings sheet that calls
  `KioskController.setColumns`. `BirdSection` builds rows of `columns`
  cards, and `BirdCard(compact:)` scales its contents by 0.68 for 3
  columns. The tour's swipe step now targets the whole bird sheet at full
  height, waits for the swipe, and advances when `BirdSheet` reports 97 %
  extent through `Guide.sheetExpanded()`.
- **Purpose:** let staff change the layout without visitors finding the
  setting, and make the tour's swipe step reliable.
- **Interacts with:** `lib/main.dart` (header logo), `lib/bird_widgets.dart`
  (grid, cards, sheets), `lib/guide.dart` (steps),
  `lib/kiosk_controller.dart` (`columns`) and `test/widget_test.dart`.
  It updates `docs/guided-tour.md` and `docs/bird-sheet-and-search-bar.md`.

## [docs/guided-tour.md](docs/guided-tour.md)

- **Covers:** the guided tour started by the Help (?) button: the 12 steps
  (what each highlights, says, and how it moves on), which steps wait for the
  visitor to act, the fallback when no bird is shown, how the blur, hole,
  heartbeat glow, hints and card placement work, touch blocking, files,
  testing status and limits. It also records removing the accent line under
  the hero subtitle.
- **How it works:** `lib/guide.dart` has a single `Guide` (current step,
  target `GlobalKey`s, navigator key) and a `GuideLayer` placed in
  `MaterialApp.builder` above the Navigator, so it covers pages and the bird
  sheet. Each frame it measures the target, blurs everything except a rounded
  hole (`BackdropFilter` in an even-odd `ClipPath`), paints a glow that
  slowly brightens and fades (3.2 s cosine cycle),
  and positions the explanation card. `_HoleBlocker` lets touches through
  the hole only on steps meant to be tried. `openBirdSheet` calls
  `birdOpened` / `birdClosed` so the tour follows the visitor into and out
  of the bird sheet. Steps scroll their target into view with
  `Scrollable.ensureVisible`.
- **Purpose:** teach first-time visitors the kiosk by having them use it,
  instead of reading a list of tips.
- **Interacts with:** `lib/main.dart` (builder, header, ? button),
  `lib/bird_widgets.dart` (targets, bird sheet hooks, old tips sheet behind
  "All tips"), `lib/kiosk_controller.dart` (language) and
  `test/widget_test.dart`. It builds on
  `docs/bird-sheet-and-search-bar.md`.

## [docs/bird-sheet-and-search-bar.md](docs/bird-sheet-and-search-bar.md)

- **Covers:** the third UI pass: removing the floating tab bar and the
  Explore, Map and More tabs; the always-visible search bar under "Explore the
  Birds" with Sort (A–Z / Z–A) and Filter pills beside it; the bird details
  sheet (layout, sizes, how dragging and back work); the new bird data (season
  months and a fun fact per bird); the map page; where the old More-tab
  content went; files changed, testing status and limits.
- **How it works:** `openBirdSheet` in `lib/bird_widgets.dart` shows a
  transparent modal bottom sheet holding a `DraggableScrollableSheet` that
  opens at 68 % of the screen, snaps there, grows to 100 % and closes when
  dragged below 30 %. A `ValueNotifier` follows the sheet's size so the
  corners square off and the content clears the status bar near full screen.
  Back pops the sheet, so the list underneath keeps its scroll position.
  "Explore on Map" pushes `MapPage` above the sheet. The search bar writes
  to `KioskController.setQuery`; `shownBirds` applies it after the filter
  and sort.
- **Purpose:** match the supplied bird-details mock-up and make the list the
  only screen, with search, sort and filter together.
- **Interacts with:** `lib/main.dart` (shell, header, home), `lib/birds.dart`
  (`months`, `funFact`), `lib/kiosk_controller.dart` (tabs and search
  open/close removed), `lib/wetland_map.dart` and `test/widget_test.dart`.
  It partly replaces `docs/glass-ui-photo-hero.md`.

## [docs/glass-ui-photo-hero.md](docs/glass-ui-photo-hero.md)

- **Status:** partly replaced by `docs/bird-sheet-and-search-bar.md`
  (tab bar, search position, bird page); still the reference for the photo,
  glass, fonts and full-screen scaling.

- **Covers:** the second pass on the UI: filling the whole screen, the sunset
  photo (and how its watermark was removed), the fixed photo that blurs as the
  list scrolls, frosted-glass surfaces everywhere, the font list (Lora,
  Playfair Display, Inter via Google Fonts) with sizes, the Help sheet that
  replaced the header search button, and the search box beside Sort and
  Filter. It includes phone screenshots, test results and limits.
- **How it works:** `KioskApp` lays every screen out 1080 units wide with a
  height that follows the real screen, and scales the system padding to match;
  the app draws behind the status and navigation bars. `KioskShell` stacks a
  `_Backdrop` (the photo, blurred by the Home scroll offset through a
  `ValueNotifier`, always blurred on other tabs) under the open tab and a
  floating glass tab bar. `HomeTab` scrolls the hero text and a glass sheet
  over the photo while `_Header` stays pinned and frosts over. `Kiosk` in
  `lib/theme.dart` builds every text style from Google Fonts, which tests
  turn off. Search text lives in `KioskController` and is applied after the
  filter and sort.
- **Purpose:** match the supplied photo and font list with an iPhone-style,
  glassy look that uses the whole screen.
- **Interacts with:** `lib/main.dart`, `lib/bird_widgets.dart`,
  `lib/theme.dart`, `lib/kiosk_controller.dart`, `lib/art.dart` (painted
  sunset removed), `pubspec.yaml` (`google_fonts`, `assets/images/`) and
  `test/widget_test.dart`. It partly replaces
  `docs/home-screen-redesign.md` and was built and installed the way
  `docs/offline-phone-install.md` describes.

## [docs/home-screen-redesign.md](docs/home-screen-redesign.md)

- **Status:** partly replaced by `docs/glass-ui-photo-hero.md` on 2026-12-14;
  still the reference for Sort, Filter, the bird data and the cards.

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

## [docs/bird-sheet-diet-status-merge.md](docs/bird-sheet-diet-status-merge.md)

- **Covers:** merging four columns into the 60-bird Excel sheet.
- **How it works:** a script matches each bird by name and Sr. No. and appends diet, IUCN status, trend and global population as columns X to AA in a new copy of the workbook.
- **Purpose:** complete the source data before it is converted for the app.
- **Interacts with:** not used by the app yet; it will feed the bird data conversion.

## [docs/final-bird-sheet-images-audio.md](docs/final-bird-sheet-images-audio.md)

- **Covers:** building the final 60-bird workbook.
- **How it works:** removes the proof columns, keeps the diet and status columns, embeds a small picture per bird and links the full picture and audio files by serial number.
- **Purpose:** the clean source for converting the birds into app data.
- **Interacts with:** not used by the app yet; two birds have no audio.

## [docs/bird-data-conversion.md](docs/bird-data-conversion.md)

- **Covers:** the 60-bird data in the app.
- **How it works:** scripts in `tool/` turn the final sheet into `lib/birds_data.dart` and shrink the pictures and audio into `assets/`. The app loads cards in batches, decodes pictures at display size and plays audio with a native player only when tapped.
- **Purpose:** show real data for every bird without slowing the kiosk.
- **Interacts with:** `lib/birds.dart` (model and filters), `lib/bird_widgets.dart` (cards, bird page, filter sheet), `lib/kiosk_controller.dart` (batching), `lib/bird_audio.dart` and `MainActivity.kt` (audio).

## [docs/bird-picture-cutouts.md](docs/bird-picture-cutouts.md)

- **Covers:** how bird pictures are prepared and drawn.
- **How it works:** transparent WebP cut-outs with the white outline removed are fitted whole on a soft green glow that matches the cards by `BirdPicture`.
- **Purpose:** centred birds (margins trimmed), a more transparent home card, no cropped birds and no white borders on cards, the bird page and the Fun Facts thumbnail.
- **Interacts with:** `lib/art.dart`, `lib/bird_widgets.dart`, `lib/birds_data.dart`, `tool/`.

## [docs/gujarati-translation.md](docs/gujarati-translation.md)

- **Covers:** the Gujarati text for every bird field.
- **How it works:** `tool/gujarati.py` holds the translations; `tool/gen.py` writes `Label(English, Gujarati)` pairs into `lib/birds_data.dart`; the bird page shows the language chosen on the home page. `tool/xg.py` adds a Gujarati sheet to a copy of the final Excel file.
- **Purpose:** the whole kiosk reads in Gujarati when that language is selected.
- **Interacts with:** `lib/birds.dart`, `lib/bird_widgets.dart`, `lib/birds_data.dart`.

## [docs/light-theme.md](docs/light-theme.md)

- **Covers:** the light theme.
- **How it works:** the colours in `Kiosk` follow a `light` flag chosen by a Dark/Light card in the staff settings; the whole app rebuilds at once and a light hero photo replaces the sunset.
- **Purpose:** a bright option for daytime kiosks with the same features.
- **Interacts with:** `lib/theme.dart`, `lib/main.dart`, `lib/settings.dart`, `lib/kiosk_controller.dart`, `lib/art.dart`, `lib/bird_widgets.dart`.

## [docs/theme-memory-and-shuffle.md](docs/theme-memory-and-shuffle.md)

- **Covers:** saving the theme, the idle shuffle, light-theme borders and the badge move.
- **How it works:** a native SharedPreferences channel stores the theme; the idle reset picks a new shuffle seed that `visibleBirds` uses, keeping built cards so nothing reloads.
- **Purpose:** the kiosk restarts in the same look and the list stays fresh for each visitor.
- **Interacts with:** `lib/prefs.dart`, `lib/kiosk_controller.dart`, `lib/birds.dart`, `lib/idle.dart`, `MainActivity.kt`.

## [docs/low-end-mode.md](docs/low-end-mode.md)

- **Covers:** the automatic low-memory mode.
- **How it works:** the native side reports device memory; `Kiosk.lite` turns off blur (`Frosted`), shrinks card pictures and batches, and caps the image cache.
- **Purpose:** smooth use on 4 GB kiosk phones.
- **Interacts with:** `lib/theme.dart`, `lib/main.dart`, `lib/bird_widgets.dart`, `lib/kiosk_controller.dart`, `lib/prefs.dart`, `MainActivity.kt`.

## [docs/pinned-explore-bar-and-sheet-hint.md](docs/pinned-explore-bar-and-sheet-hint.md)

- **Covers:** the scrolling behaviour of the home page and the bird sheet hint.
- **How it works:** an overlay bar holds the Explore controls and follows the sheet, then pins; the top bar fades out; a Home button calls `goHome`; the bird sheet shows a bouncing arrow and blends to a solid colour as it rises.
- **Purpose:** keep search and language always reachable and show there is more to read.
- **Interacts with:** `lib/main.dart`, `lib/bird_widgets.dart`, `lib/kiosk_controller.dart`, `lib/guide.dart`.

## [docs/bird-size-habitat-and-clean-description.md](docs/bird-size-habitat-and-clean-description.md)

- **Covers:** five extra bird facts with Gujarati translation and the removal of eBird/source text from descriptions.
- **How it works:** `tool/details.json` plus `tool/gujarati.py` feed `tool/gen.py` (app data) and `tool/merge_details.py` / `tool/xg.py` (Excel v2); the bird page shows them as extra rows.
- **Purpose:** richer bird pages and a cleaner description for visitors.
- **Interacts with:** `lib/birds.dart`, `lib/birds_data.dart`, `lib/bird_widgets.dart`, `tool/` scripts.

## [docs/bird-qr-card.md](docs/bird-qr-card.md)

- **Covers:** the "Take it with you" QR card on the bird page.
- **How it works:** `_QrCard` builds a text of the bird's details in the current language and draws it as a QR with the `qr` package; no internet needed.
- **Purpose:** lets visitors keep a bird's details on their phone.
- **Interacts with:** `lib/bird_widgets.dart`, `lib/birds.dart`, `pubspec.yaml`.

## [docs/bird-pdf-cards.md](docs/bird-pdf-cards.md)

- **Covers:** the 60 bird PDFs and the QR link to them.
- **How it works:** `tool/gen.py` writes `tool/pdf_data.json`; `tool/render_cards.ps1` draws the pages; `tool/make_pdfs.py` builds `N.pdf`; `lib/pdf_link.dart` holds the web address the QR points to.
- **Purpose:** lets visitors keep a bird's full card on their phone.
- **Interacts with:** `_QrCard` in `lib/bird_widgets.dart`, `Bird.number`, `assets/birds`.

## [docs/bird-page-layout.md](docs/bird-page-layout.md)

- **Covers:** the rearranged bird detail page.
- **How it works:** `_content`, `_BirdCall`, `_DetailsCard` and `_QrCard` in `lib/bird_widgets.dart` lay out the same facts as a side-by-side hero, a three-stat strip, two-column detail cards, Fun Facts and a QR download card.
- **Purpose:** a shorter page that needs less scrolling.
- **Interacts with:** `lib/birds.dart`, `lib/pdf_link.dart`, `lib/theme.dart`.

## [docs/home-logo-strip.md](docs/home-logo-strip.md)

- **Covers:** the three-logo strip above the home header.
- **How it works:** `_Header` in `lib/main.dart` shows the logos from `assets/logos/`, with a dark flamingo logo in the light theme and a white one in the dark theme.
- **Purpose:** shows the partners and the sanctuary identity at the top of the screen.
- **Interacts with:** `lib/main.dart`, `lib/theme.dart`, `pubspec.yaml`.

## [docs/page-polish-and-app-icon.md](docs/page-polish-and-app-icon.md)

- **Covers:** four small changes: mating text without source notes, the About heading style, the half-open bird sheet and the launcher icon.
- **How it works:** `tool/details.json` feeds `tool/gen.py`, the PDFs and the Excel; `Kiosk.serif(style:)` and `_BirdSheetState` in `lib/`; icon PNGs in `android/app/src/main/res`.
- **Purpose:** polish of the bird page and the app's identity.
- **Interacts with:** `lib/theme.dart`, `lib/bird_widgets.dart`, `lib/birds_data.dart`, `tool/`.

## [docs/search-and-sheet-language-button.md](docs/search-and-sheet-language-button.md)

- **Covers:** the improved bird search and the language button on the bird page.
- **How it works:** `normalizeSearch` and `BirdSearch.searchRank` in `lib/birds.dart` rank matches; `shownBirds` in `lib/kiosk_controller.dart` uses them; `_BackButton` in `lib/bird_widgets.dart` is reused for the language button.
- **Purpose:** searches that find what visitors mean, and switching language without leaving a bird.
- **Interacts with:** `lib/birds.dart`, `lib/kiosk_controller.dart`, `lib/bird_widgets.dart`.

## [docs/animated-loading-screen.md](docs/animated-loading-screen.md)

- **Covers:** the animated loading picture shown at app start.
- **How it works:** the still first frame is the Android launch picture; `lib/loading_screen.dart` then plays `assets/splash/loading.webp` in the same layout for 3.2 seconds and fades out; `KioskApp` in `lib/main.dart` shows it on top of the home page while the home page loads underneath.
- **Purpose:** a branded, smooth opening instead of a black screen.
- **Interacts with:** `lib/main.dart`, `lib/loading_screen.dart`, `android/app/src/main/res/drawable*/launch_background.xml`, `pubspec.yaml`, `test/widget_test.dart`.

## [docs/release-build-and-low-end-mode.md](docs/release-build-and-low-end-mode.md)

- **Covers:** the release (optimised) build and the low-end mode.
- **How it works:** `isLowEnd` in `MainActivity.kt` (memory under about 4.7 GB, low-RAM flag, or under 2 GB free storage) sets `Kiosk.lite`, which `lib/theme.dart`, `lib/main.dart`, `lib/bird_widgets.dart` and `lib/wetland_map.dart` read to drop blur, shadows and endless animations.
- **Purpose:** smooth running on 4 GB and low-storage phones.
- **Interacts with:** `android/app/src/main/kotlin/.../MainActivity.kt`, `lib/theme.dart`, `lib/wetland_map.dart`, `docs/animated-loading-screen.md`.

## [docs/search-keyboard-scroll-and-flamingo-voice.md](docs/search-keyboard-scroll-and-flamingo-voice.md)

- **Covers:** the search scrolling above the keyboard and the Greater Flamingo audio.
- **How it works:** the search box signals the home page (`KioskController.searchFocused`), which scrolls the list so the Explore bar pins at the top; the sheet grows to the visible area while the keyboard is open; `assets/audio/5.mp3` is linked in `lib/birds_data.dart`.
- **Purpose:** results stay visible while typing; every bird with a recording can play it.
- **Interacts with:** `lib/main.dart`, `lib/bird_widgets.dart`, `lib/kiosk_controller.dart`, `lib/birds_data.dart`, `assets/audio/`.

## [docs/exit-confirmation-and-heading-weight.md](docs/exit-confirmation-and-heading-weight.md)

- **Covers:** the exit confirmation box and the heading style change.
- **How it works:** `KioskShell` in `lib/main.dart` wraps the home page in a `PopScope` that blocks the system Back, shows `_ExitDialog`, and calls `SystemNavigator.pop()` only on Exit; `_FactsRow` and `_DetailsCard` in `lib/bird_widgets.dart` use weight 800 and sizes 31 and 29.
- **Purpose:** stops accidental exits from a public kiosk; clearer headings.
- **Interacts with:** `lib/main.dart`, `lib/bird_widgets.dart`, `lib/theme.dart`.

## [docs/header-staff-logo.md](docs/header-staff-logo.md)

- **Covers:** the home header change and the new way into the staff settings.
- **How it works:** `_Header` in `lib/main.dart` no longer draws the bird logo or the Nal Sarovar / Bird Sanctuary text; `StaffHold` in `lib/settings.dart` wraps the Forest Department logo and calls `openStaffSettings` after a 2 second hold, which still asks for the staff password.
- **Purpose:** a cleaner top bar, and a simple hidden entry for staff.
- **Interacts with:** `lib/main.dart`, `lib/settings.dart`, `test/widget_test.dart`.

## [docs/language-button-icon.md](docs/language-button-icon.md)

- **Covers:** the new look of the language switch buttons.
- **How it works:** `_Header` in `lib/main.dart` and the bird page's `_BackButton` in `lib/bird_widgets.dart` draw `LanguageIcon` (theme.dart, `assets/logos/language.png` tinted to the theme colour, original ring removed); the three-dots menu row shows the target language name only.
- **Purpose:** a cleaner, language-neutral button.
- **Interacts with:** `lib/main.dart`, `lib/bird_widgets.dart`, the Help sheet text and the guided tour's Language step.

## [docs/gujarati-keyboard-and-exact-search.md](docs/gujarati-keyboard-and-exact-search.md)

- **Covers:** the Gujarati on-screen keyboard and the new search rule.
- **How it works:** in Gujarati mode the search box hides the phone keyboard and `lib/gujarati_keyboard.dart` (shown by `KioskShell` when `KioskController.gujaratiKeyboard`) edits the query; `Bird.matchesName` in `lib/birds.dart` keeps a bird only if the typed text is an unbroken run inside its English, Gujarati or scientific name; `KioskController.shownBirds` applies it.
- **Purpose:** typing in Gujarati whatever the phone has installed, and predictable name-only search results.
- **Interacts with:** `lib/bird_widgets.dart` (search box), `lib/main.dart`, `lib/kiosk_controller.dart`, `lib/birds.dart`.

## [docs/details-card-blur-and-sort-icon.md](docs/details-card-blur-and-sort-icon.md)

- **Covers:** three visual changes on the bird page and the sort button.
- **How it works:** `_DetailsCard` uses weight 300 values and 31 px headings; `openBirdSheet` pushes `_BlurredSheetRoute`, whose `buildModalBarrier` adds a `BackdropFilter` blur (stronger dim instead on low-end phones); the sort button in `BirdControls` shows a turning `Icons.autorenew_rounded` with AZ/ZA text, driven by `KioskController.sortTaps` and `ascending`.
- **Purpose:** easier reading of the details, a clear focus on the open bird page, and a sort button whose state is readable.
- **Interacts with:** `lib/bird_widgets.dart`, `lib/kiosk_controller.dart`, `lib/theme.dart` (`Kiosk.lite`).

## [docs/india-in-start-location.md](docs/india-in-start-location.md)

- **Covers:** adding "India" to the start location text of the Indian birds.
- **How it works:** the location strings of birds 5 and 6 in `lib/birds_data.dart` (and the matching entries in `tool/gujarati.py`) now read "(Gujarat, India)" / "(ગુજરાત, ભારત)"; the Comes From box still comes from the `origins` list.
- **Purpose:** the Comes From and Starts migrating facts agree.
- **Interacts with:** `lib/birds_data.dart`, `tool/gen.py`, `tool/gujarati.py`, the Excel sheets and PDFs (not updated).

## [docs/reasons-and-gujarati-names.md](docs/reasons-and-gujarati-names.md)

- **Covers:** the data from `Nal_Sarovar_60_Gujarati_Reasons.xlsx`: Gujarati names (column Y), the reason for coming to Nal Sarovar (column Z), and scientific names in Gujarati letters. Column AA is not used.
- **How it works:** `tool/gen.py` reads `tool/sheet_extra.json` and `tool/reasons_gu.py` and writes `scientificGu` and `reason` for each bird in `lib/birds_data.dart`. The bird page shows the reason in a full-width card at the top of the details card; `Bird.scientificOf` gives the Gujarati scientific name in Gujarati mode, and search also matches it.
- **Purpose:** tell visitors why each bird uses the wetland, and read fully in Gujarati.
- **Interacts with:** `lib/birds.dart`, `lib/bird_widgets.dart`, `lib/birds_data.dart`, `tool/gen.py`; the PDFs and old Excel are not regenerated.

## [docs/instant-filters.md](docs/instant-filters.md)

- **Covers:** filters applying without pressing the Show button.
- **How it works:** `_FilterSheetState._apply` in `lib/bird_widgets.dart` calls `KioskController.setFilter` on every choice and on Clear all; Show only closes the sheet.
- **Purpose:** the list matches the ticked filters however the sheet is closed.
- **Interacts with:** `lib/bird_widgets.dart`, `lib/kiosk_controller.dart`.

## [docs/plain-trend-wording.md](docs/plain-trend-wording.md)

- **Covers:** replacing contradictory wording such as "Stable (uncertain)" and "common to uncommon".
- **How it works:** `tool/gujarati.py` (`TREND_EN`, `TREND`, `STATUS`, `clean_about`) and `tool/gen.py` produce the new text in `lib/birds_data.dart`.
- **Purpose:** facts that visitors can read without confusion.
- **Interacts with:** `tool/gen.py`, `tool/gujarati.py`, `tool/pdf_data.json`; the PDFs and Excel are not regenerated.

## [docs/flying-range.md](docs/flying-range.md)

- **Covers:** the "Flying range" card on each bird page and the final Excel.
- **How it works:** `tool/gen.py` reads `flying_range` from `tool/sheet_extra.json` into `Bird.flyingRange`; `_DetailsCard` shows it as a full-width last card. All values are marked approximate.
- **Purpose:** tell visitors how fast each bird flies.
- **Interacts with:** `lib/birds.dart`, `lib/bird_widgets.dart`, `lib/birds_data.dart`, `tool/gen.py`; the PDFs are not regenerated.

## [docs/details-card-alignment.md](docs/details-card-alignment.md)

- **Covers:** keeping text inside the details cards on the bird page.
- **How it works:** each pair of cards in `_DetailsCard` is a one-row `Table` sized from real layout.
- **Purpose:** aligned cards with no spilled text.
- **Interacts with:** `lib/bird_widgets.dart`.

## [docs/vector-loading-picture.md](docs/vector-loading-picture.md)

- **Covers:** the still vector loading picture that replaced the animation.
- **How it works:** `lib/loading_art.dart` draws the SVG path; `lib/loading_screen.dart` shows it for 2 seconds; the Android launch picture is a render of the same drawing.
- **Purpose:** a sharp loading page.
- **Interacts with:** `lib/loading_screen.dart`, `lib/main.dart`, `pubspec.yaml`; replaces the animation in `docs/animated-loading-screen.md`.

## [docs/comes-from-icon-and-flying-speed.md](docs/comes-from-icon-and-flying-speed.md)

- **Covers:** showing the full Comes From text, the breeding season nest icon, the Black-tailed Godwit wording and renaming Flying range to Flying speed.
- **How it works:** `_FactsRow` no longer limits lines; `_NestPainter` draws the icon; `tool/gen.py` drops the tagged-bird note for bird 40.
- **Purpose:** complete, clear facts on the bird page.
- **Interacts with:** `lib/bird_widgets.dart`, `lib/birds_data.dart`, `tool/gen.py`, `tool/gujarati.py`; supersedes the heading in `docs/flying-range.md`. PDFs not regenerated.

## [docs/help-card-blur.md](docs/help-card-blur.md)

- **Covers:** the blurred background and solid card for Help: the guided tour card (`lib/guide.dart`) and the tips sheet.
- **How it works:** `openHelpSheet` calls `showGlassSheet` with `focus: true`, which uses `_BlurredSheetRoute` and a 97% opaque card, also on low-end phones.
- **Purpose:** keep attention on the help text.
- **Interacts with:** `lib/bird_widgets.dart`, `lib/guide.dart` (opens Help after the tour).

## [docs/behaviour-details.md](docs/behaviour-details.md)

- **Covers:** the six behaviour cards added to every bird's About section.
- **How it works:** `tool/behaviour.json` (copied from the v3 Excel) holds the English and Gujarati text and `tool/behaviour.py` loads it; `tool/gen.py` writes them into `lib/birds_data.dart`; `_DetailsCard` in `lib/bird_widgets.dart` shows them.
- **Purpose:** tell visitors when and how each bird lives, and when to look for it.
- **Interacts with:** `lib/birds.dart` (new `Bird` fields), `lib/birds_data.dart`, `tool/gen.py`. Values are general knowledge and unchecked; Gujarati needs a native check; PDFs not regenerated.

## [docs/language-swap-animation.md](docs/language-swap-animation.md)

- **Covers:** the swap animation (circular arrows between the letters, which turn, and sliding letters) on the language button, on the home page and in the bird card.
- **How it works:** `SwapLanguageIcon` (`lib/theme.dart`) places "A" and "અ" with `AnimatedPositioned`; the home bar (`lib/main.dart`) passes it the current language, so a switch makes one letter slide down and the other up.
- **Purpose:** show visitors that the language changed.
- **Interacts with:** `KioskController.gujarati`; the bird card's language button uses the same widget.

## [docs/powered-by-footer.md](docs/powered-by-footer.md)

- **Covers:** the "POWERED BY BYTEOSAURUS | © 2026" line at the end of pages.
- **How it works:** the `PoweredBy` widget (`lib/theme.dart`) is the last item of the home list (`lib/main.dart`), the bird page (`lib/bird_widgets.dart`), the Help card and the staff settings (`lib/settings.dart`).
- **Purpose:** credit the maker on every page, as on the start screen.
- **Interacts with:** the theme colours (`Kiosk.cream`); pop-ups such as filters and the exit question do not show it.

## [CLAUDE.md](CLAUDE.md)

- **Covers:** the mandatory documentation rule.
- **How it works:** Claude Code reads it when working in this folder.
- **Purpose:** keep documentation current without reminders.
- **Interacts with:** requires `docs/`, `docs/index.md` and this file to be updated
  together.

## [docs/index.md](docs/index.md)

- **Covers:** a one-line summary of each document.
- **Purpose:** quick navigation. It must be updated together with this file.

## docs/byteosaurus-web-build.md
Covers how the kiosk branch `salomi/features/updated-ui` was copied into the `byteosaurus` Flutter project and built for the web. The UI and code are unchanged; only the package name and web metadata differ. It exists so the same app can be hosted on the Byteosaurus domain as static files from `build/web`, independent of the original kiosk project.

Also covers `perf_guard.dart`: automatic low-graphics switch for slow computers, and the `?graphics=low|high` address options.

Also covers the web Download Bird Card button in the bird sheet, which replaces the QR code on the web build.

- Bird card PDF in the website's look (generated page, English + Gujarati, follows light/dark theme, clickable Powered by Byteosaurus link): `lib/bird_card_html.dart`, `lib/open_html*.dart`.

## docs/web-performance.md
Lists the performance features of the web app: low-graphics mode and its start-up detection (`device_hint*.dart`, `prefs.dart`), the slow-frame guard (`perf_guard.dart`), the staged bird list, and the inline launch picture in `web/index.html`. It also records what has not been measured on a real low-end phone.

Also covers the bundled fonts in assets/fonts and how theme.dart uses them (with Gujarati fallback).
- New-design bird PDFs for the kiosk QR codes: `tool/make_new_pdfs.py`, `tool/export_cards_test.dart` (see docs/bird-pdf-cards.md).
- `lib/pdf_link.dart`: QR code addresses, now on Vercel (`pdfBaseUrl`, `pdfFiles`).
