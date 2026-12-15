# Final bird sheet: images and audio

## Purpose
Produce `Nal_Sarovar_60_FINAL.xlsx`, the clean 60-bird source for the app, from `Nal_Sarovar_60_COMPLETE_merged.xlsx`.

## Technical details
- Removed the proof and checking columns L to W of the "Final 60 Birds" sheet, and their links.
- Kept A to K, then the four merged columns (diet, IUCN status, trend, global population) as L to O.
- Added P "Image" (a 140 px picture inside each cell), Q "Image File" and R "Audio File". Q and R are relative links to `Pictures/` and `Voice/`, so the workbook must stay in the same folder as those two folders.
- Files are matched by the number at the start of the file name. Picture 60 is `montagus-harrier.png` and still matched.
- Pictures are shrunk to small JPEGs for the cells only; the full files are untouched.
- Audio is linked, not embedded. Excel cannot play audio in a cell.
- Birds 5 (Greater Flamingo) and 50 (Grey Wagtail) have no audio file; the cell says "Not available".
- The other six sheets are unchanged.

## Steps
1. Match pictures and audio to Sr. No.
2. Shrink the pictures with ffmpeg.
3. Rewrite the sheet XML, add the drawing and links, then check every XML part parses.
