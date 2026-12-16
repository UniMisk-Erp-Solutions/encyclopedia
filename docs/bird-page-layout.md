# Bird page layout (compact hero, two-column details)

## Purpose
A cleaner, shorter layout for the bird's detail page, following the new mock-up. Every fact is the same as before; only the arrangement changed.

## Technical details (`lib/bird_widgets.dart`)
- Hero: the back button sits alone at the top left. Below it, the status pill, name, scientific name and a compact "Listen to its call" pill are on the left, and the bird picture (440 px wide, no glow background) is on the right (`_content`, `_BirdCall`).
- Then the three-stat strip (Arrives, Comes From, Distance; `_FactsRow`), About, and the details: ten small bordered cards in two columns with equal heights per row (`_DetailsCard`, `IntrinsicHeight`).
- Fun Facts card with the small bird picture on the right (`_FunFact`), and at the bottom a mint card with the QR code on the left, "Scan to Download Bird Card" and its line in the middle, and a download icon on the right (`_QrCard`). The QR opens the bird's PDF (see bird-pdf-cards.md).
- Theme colours are kept (dark and light themes); English and Gujarati texts are kept, with Gujarati for the new QR card wording.
