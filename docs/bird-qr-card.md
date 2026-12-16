# QR card at the end of the bird page

## Purpose
A card at the bottom of every bird's page ("Take it with you") with a QR code. Scanning it with a phone camera shows the bird's details as text on the phone.

## Technical details
- `_QrCard` and `_QrPainter` in `lib/bird_widgets.dart`, placed after the Fun Facts card. The code is drawn with the small pure-Dart `qr` package (`pubspec.yaml`), black on a white rounded square so phones read it in both themes.
- The text inside is made from the bird's data in the language being read (English or Gujarati): name, scientific name, status and arrival, size, weight, food, habitat, breeding season and the sanctuary name. It needs no internet and no server, so it also works in the kiosk's offline setup. If the text passes 900 bytes, the longest lines are dropped so the code stays easy to scan.
- A phone shows the text (some phones offer to copy or share it). It is not a web link: a link to a page needs a website that does not exist yet. If one is built later, put the bird's page address in the QR instead.

## Steps to change
Edit `_QrCard._text()` to change what the code holds.
