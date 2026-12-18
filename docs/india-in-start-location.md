# India written with the Indian start locations

## Problem
A bird's page showed "Comes From: India, Central Asia" but "Starts migrating" showed only "Great Rann of Kutch (Gujarat); also Central Asia (Kazakhstan)", so the place did not say it is in India.

## Change
The start locations that are in India now say so, in English and Gujarati, everywhere the text appears (the "Starts migrating" line and the bird's About sentence "It comes from ..."):
- Greater Flamingo (5): "Great Rann of Kutch (Gujarat, India); also Central Asia (Kazakhstan)" / "કચ્છનું મોટું રણ (ગુજરાત, ભારત); સાથે મધ્ય એશિયા (કઝાખસ્તાન)".
- Lesser Flamingo (6): "Rann of Kutch region salt pans (Gujarat, India)" / "કચ્છના રણ વિસ્તારના મીઠાના અગરો (ગુજરાત, ભારત)".

These are the only two birds whose "Comes From" includes India; every other bird's start location is outside India, so nothing else changed. The edits are in `lib/birds_data.dart` and in the translation table `tool/gujarati.py` (so regenerating keeps them). `tool/gen.py` still finds India from the words "Gujarat" or "Rann".

## Not changed
The Excel sheets (`Nal_Sarovar_60_FINAL*.xlsx`) and the already-made bird PDFs still have the old wording; change the "Starts at / location" cell of birds 5 and 6 and regenerate the PDFs if they should match.

## Update: the place in Comes From
The "Comes From" fact now names the place too, not only the region. `Bird.indiaPlace` (`lib/birds.dart`) holds it for birds that come from India, and `_comesFrom` in `lib/bird_widgets.dart` writes it as "<place>, India":
- Greater Flamingo: "Great Rann of Kutch, India; Central Asia" (Gujarati: "કચ્છનું મોટું રણ, ભારત; મધ્ય એશિયા").
- Lesser Flamingo: "Rann of Kutch, India" (Gujarati: "કચ્છનું રણ, ભારત").
Other birds still show their regions (for example "Europe, Siberia"), with a comma between them; when a place is shown the parts are separated by a semicolon. The places are set in `lib/birds_data.dart` and in `INDIA_PLACE` in `tool/gen.py`, so regenerating keeps them.
