# Bird PDF cards and the QR link

## Purpose
One PDF per bird with every detail the app shows (picture, description, details, fun fact), laid out in order, in English (page 1) and Gujarati (page 2). Visitors scan the QR on the bird's page to download it to their phone.

## Technical details
- `tool/gen.py` also writes `tool/pdf_data.json` (all texts, English and Gujarati, same data as the app).
- `tool/render_cards.ps1` (Windows PowerShell, WPF text engine, which shapes Gujarati correctly) draws each page as a tall JPEG using `assets/birds/N.webp`. `tool/make_pdfs.py` wraps the two pictures into `N.pdf` (plain PDF, no libraries). Output: `Bird PDFs/1_Great_Crested_Grebe.pdf ... 60_Montagus_Harrier.pdf` (number, then bird name), about 0.8 MB each. The text in a PDF is part of the picture, so it cannot be selected or copied.
- Run: `powershell -Sta -File tool/render_cards.ps1 -Data tool/pdf_data.json -Assets assets -Out <image folder>`, then `python tool/make_pdfs.py <image folder> "Bird PDFs"`.
- A QR code cannot hold a PDF (about 3 KB maximum), so it holds a link. `lib/pdf_link.dart` has `pdfBaseUrl`; the QR on the bird page (`_QrCard`) then holds `<pdfBaseUrl><bird number>.pdf`. While `pdfBaseUrl` is empty, the QR holds the bird's details as plain text (see bird-qr-card.md).

## Steps to switch on the PDF link
1. Upload the 60 PDFs to a web address.
2. Put that address (ending in `/`) in `pdfBaseUrl` and build the app again.

## Update: QR as a tiny web page (no hosting)
With `pdfBaseUrl` empty and `qrAsPage = true` (`lib/pdf_link.dart`), the QR holds a `data:text/html` address: a small page with the bird name, status, About, size, weight, food, habitat, breeding, mating and population (as many as fit in about 1,500 bytes, in the language being read). A phone browser that accepts such addresses draws it with no internet or hosting; there is no picture because it would not fit. Some phones and scanner apps refuse `data:` addresses and show text or search instead; then set `qrAsPage` to false, or host the pages/PDFs and set `pdfBaseUrl`.

## Google Drive links (current)
Each bird's PDF has its own Google Drive link. `tool/pdf_links.json` and `lib/pdf_link.dart` (`pdfFileIds`: bird number -> Drive file id) hold them, bird 1 to 60 in order. The QR on a bird's page opens `https://drive.google.com/file/d/<id>/view`, so scanning with the normal camera opens that bird's PDF. The Excel "Bird PDF" column links to the same addresses. The `data:` page idea does not work on phones (tested), so `qrAsPage` is false.

To change a link, edit `tool/pdf_links.json`, run the Excel steps again and update `lib/pdf_link.dart`.

## New design PDFs (same as the website)
The QR code opens the PDF stored on Google Drive, not a file made by the app, so the old design stays until the Drive files are replaced. `python tool/make_new_pdfs.py "<output folder>"` (after `flutter build web --release`; needs Google Chrome) makes all 60 PDFs in the website's design, dark theme, with the same file names as the old ones. `tool/export_cards_test.dart` writes the card pages for it.

Replace the files on Drive so that each keeps its file id: in the Drive folder with the old PDFs, upload the new ones and choose "Replace existing file" (not "Keep both files"). The ids in `lib/pdf_link.dart`, the QR codes and the Excel links then stay valid, with no new app build.

## QR codes now open the PDFs on Vercel (current)
The QR code opens `https://nalsarovar-birds.vercel.app/<file name>.pdf` (`pdfBaseUrl` and `pdfFiles` in `lib/pdf_link.dart`), in the website's design. This replaces the Google Drive links in the app; the Excel sheet still has the Drive links. An APK older than 1.0.2 still opens the Drive files.

- Vercel project `nalsarovar-birds` in the team `mithil1105s-projects`. Its build copies `bird-pdfs/` from one commit of the public GitHub branch `byteosaurus-web`. If the project is deleted or renamed, the QR codes stop working.
- To change the PDFs: make them again with `tool/make_new_pdfs.py`, push them to `bird-pdfs/`, and deploy again with the new commit id. Keep the file names, then no new APK is needed.
- `bird-pdfs/` is only on GitHub, not in this folder: do not remove it when copying the project to the branch.
