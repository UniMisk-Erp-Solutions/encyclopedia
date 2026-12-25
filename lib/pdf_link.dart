// Each bird's PDF, in the website's design. The QR code on a bird's page opens
// that bird's own PDF. They are on Vercel (project nalsarovar-birds); see
// docs/bird-pdf-cards.md. The old Google Drive ids are in tool/pdf_links.json.

const pdfBaseUrl = 'https://nalsarovar-birds.vercel.app/';

/// Bird number -> PDF file name.
const pdfFiles = <int, String>{
  1: '1_Great_Crested_Grebe.pdf',
  2: '2_Great_White_Pelican.pdf',
  3: '3_Dalmatian_Pelican.pdf',
  4: '4_White_Stork.pdf',
  5: '5_Greater_Flamingo.pdf',
  6: '6_Lesser_Flamingo.pdf',
  7: '7_Greylag_Goose.pdf',
  8: '8_Ruddy_Shelduck.pdf',
  9: '9_Northern_Pintail.pdf',
  10: '10_Eurasian_Teal.pdf',
  11: '11_Northern_Shoveler.pdf',
  12: '12_Garganey.pdf',
  13: '13_Eurasian_Wigeon.pdf',
  14: '14_Gadwall.pdf',
  15: '15_Common_Pochard.pdf',
  16: '16_Tufted_Duck.pdf',
  17: '17_Ferruginous_Duck.pdf',
  18: '18_Red_crested_Pochard.pdf',
  19: '19_Mallard.pdf',
  20: '20_Common_Crane.pdf',
  21: '21_Demoiselle_Crane.pdf',
  22: '22_Eurasian_Coot.pdf',
  23: '23_Baillons_Crake.pdf',
  24: '24_White_tailed_Lapwing.pdf',
  25: '25_Common_Ringed_Plover.pdf',
  26: '26_Pacific_Golden_Plover.pdf',
  27: '27_Pied_Avocet.pdf',
  28: '28_Common_Snipe.pdf',
  29: '29_Common_Sandpiper.pdf',
  30: '30_Curlew_Sandpiper.pdf',
  31: '31_Wood_Sandpiper.pdf',
  32: '32_Marsh_Sandpiper.pdf',
  33: '33_Little_Stint.pdf',
  34: '34_Temmincks_Stint.pdf',
  35: '35_Dunlin.pdf',
  36: '36_Ruff.pdf',
  37: '37_Spotted_Redshank.pdf',
  38: '38_Common_Greenshank.pdf',
  39: '39_Common_Redshank.pdf',
  40: '40_Black_tailed_Godwit.pdf',
  41: '41_Eurasian_Curlew.pdf',
  42: '42_Ruddy_Turnstone.pdf',
  43: '43_Black_headed_Gull.pdf',
  44: '44_Brown_headed_Gull.pdf',
  45: '45_Lesser_Black_backed_Gull.pdf',
  46: '46_White_winged_Tern.pdf',
  47: '47_Gull_billed_Tern.pdf',
  48: '48_Caspian_Tern.pdf',
  49: '49_White_Wagtail.pdf',
  50: '50_Grey_Wagtail.pdf',
  51: '51_Citrine_Wagtail.pdf',
  52: '52_Western_Yellow_Wagtail.pdf',
  53: '53_Western_Marsh_Harrier.pdf',
  54: '54_Rosy_Starling.pdf',
  55: '55_Whiskered_Tern.pdf',
  56: '56_Barn_Swallow.pdf',
  57: '57_Greater_Spotted_Eagle.pdf',
  58: '58_Green_Sandpiper.pdf',
  59: '59_Bar_headed_Goose.pdf',
  60: '60_Montagus_Harrier.pdf',
};

/// The address the QR code opens for a bird.
String pdfUrl(int number) => '$pdfBaseUrl${pdfFiles[number]}';

/// With no web address, a QR code can hold a tiny web page written inside the
/// code itself. Phones do not open those (tested), so this stays off.
const qrAsPage = false;
