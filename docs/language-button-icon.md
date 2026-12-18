# Language button icon

## Change
The language buttons no longer show the text "ગુ" / "EN" (the Gujarati letters did not look good in the small round button). They now show the supplied picture: an "A" and a Gujarati letter with two arrows between them (`assets/logos/language.png`):
- the round button in the home header (`_Header` in `lib/main.dart`);
- the round button at the top right of a bird page (`_BackButton` in `lib/bird_widgets.dart`, with `language: true`).

## How the picture was prepared
The original (`11.png`, 1254 px, a white shape on a transparent background) had its own thin circle around it. That ring was cut away (everything farther than 500 px from the centre), so only the "A" and the letter with arrows remain; the button's own green glass circle (and its thin border) is the only circle. The shape was cropped tight, centred in a square and reduced to 256 px (`assets/logos/language.png`, white on transparent).

## How it is drawn
`LanguageIcon` in `lib/theme.dart` draws the picture tinted with the theme colour (`Kiosk.cream`, the same colour as the ? button's icon), so it stays readable in the dark and light themes. It is 68 px wide in the home button and 60 px in the bird page button, inside circles of about 104 and 100 px. The button's behaviour is unchanged: one touch switches between English and Gujarati, and the widget keys (`language`, `sheet-language`) stay the same.

## Other text
In the three-dots menu the row still reads "ગુજરાતી" or "English" (the language you will switch to, with the translate icon); the small "ગુ"/"EN" tag at its end is removed. The Help sheet's language tip was reworded to "The language button switches between Gujarati and English" (also in Gujarati).
