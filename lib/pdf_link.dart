// Each bird's PDF on Google Drive. The QR code on a bird's page opens that
// bird's own PDF. Bird number -> Google Drive file id (also in
// tool/pdf_links.json, which the Excel sheet uses).

const pdfFileIds = <int, String>{
  1: '1C-j72qGp7JS1X55U6ZClJQX9weYn0qbY',
  2: '1CFg6YbjDGevOnbYywdVncKAgdQRtUano',
  3: '179Lq_6WA_YtsSUdw5YyZ183kdnAV1JUy',
  4: '1wQZCJiauYt1pnN1u8hbG_qOHC_1IUO9L',
  5: '1fZA6KDxBE4RSO-udFY_ZxzvUjQvw52RY',
  6: '1dnNd0Z2KQm_uCH3eSmP8VvViuJg7rQFu',
  7: '1KsnHcGqTx6wmRjl_4VOlya9lbbqNs-zl',
  8: '1vjfrmA0vu3kdl_VNmNrLHXfkmjZ8SZac',
  9: '10ep6kw82q9eL80evCqQdaSkmTsdqsx3Q',
  10: '1QCOJnKLfqCgHjh4LHap1O-uVg39b2LAE',
  11: '1_yK__1B2_3d-LoQyJmQqFqmHmVz_XIKa',
  12: '1Q5F7LXURdoS4mdrUE6O1gaXl61pEv1Q5',
  13: '1EbthI-AFPkKMhPDNrQFFsyKBkonuM1Ca',
  14: '1XUc7BJkeS863s-pu8jcIxbiGPE2aRjXn',
  15: '1Yj7Usps5Tc1SXOpK747BGS5lBsz8kr83',
  16: '1VtEZnBWHBGBDhVbUASijXGxoj4pslPGe',
  17: '1LLfbJC6_FfQATsIN91NMbUdfOJPfMDJD',
  18: '18ek2_SJdjd7lLOQR4ZT7fXykOTyApaN5',
  19: '111yB_j8s_YQf7LTWjN8fBCsIdA2xF9mE',
  20: '1ZeN7pNzyetTby5o4EF11LamfZ9gZU2aI',
  21: '1XOHcMB5JXVhYDdDOSwQj51uvAJsEnQXp',
  22: '13CcUvHF6hgM0HRa0sz83vvS-Y1mO7cUk',
  23: '1UZUJCwBnJdrSz74Hyuk8SO0DvZDHZ_YB',
  24: '1Si9tWwNGUX8e0qJH_6QooS5qRCzEmEQf',
  25: '1xRt1YkhAHliB4J3uKayFh5Lwu_5_qsaK',
  26: '1PiW6U9eo4jKseZLAaqWf2glpmyP_sBA6',
  27: '1JRTsjkFodOeH1RCU4O56nHnp2z9fcxV2',
  28: '1bzE5kst4_5AoLMQZBYzi-cxpTdYgjh5V',
  29: '1oXyfaTlkH5EK4CfdZRQPSVA1wfWXoxvE',
  30: '1H9k4fCtIGACxk0MwiahkJ8fLmQz830BF',
  31: '1Z0Jz07gMX6eP4VJ1nj7fPepj4z_vgRji',
  32: '1mBvQgJcrOmvcrqxUuf1hrNr9bcU8NPUz',
  33: '114MZo778tzsTafEyV9fuknRkrTR_3fTO',
  34: '1ytzt-6lfiLyumFdEk7elOucqzw_BO6N4',
  35: '1J_-qbZGkB8IM2hT0g5kzaw44rLl0CJ16',
  36: '1_CyfzVG2eFNBG3vFvhbvGglbcrFe7VBv',
  37: '14MJeBnV6YWtvyF5OQ2bFsZUirQ4_KF13',
  38: '1o_U0DME89aKtQEiFnnTw6V6nDDIC6au7',
  39: '1icBmbj8V_Ew2p-KCDAj-lSkYzq0m4X6U',
  40: '1-9-lSlYU6lf0QKJJRnvgnSverJ5SgbxZ',
  41: '1a6K6TLSjiBLxJGtUBWH5OmR0ooEtMXox',
  42: '1O-7yDsp6Umg0AW1or90qSDbcfH_FafAC',
  43: '1__mzAC1p1gAL9TJpPS3NMxi6qMWWytfF',
  44: '1RZvJ1lnZYWH8VDkpz-ayVPEgJqF9RVYH',
  45: '1XYTUsPy8s-oJKECTffvpaFNuw76wyrwd',
  46: '1hAM57tyqsVNACPnIcl2RXlTd6J05RAuE',
  47: '1dsALsBRVumVuGX3Uy58DSjoqITq5jPhO',
  48: '1aWMFns6qBF3fEk3b21cy1nBGVJhKz6sZ',
  49: '1MpCJ8KDclaNhAS8DDjkr82q1vg2joWCO',
  50: '11wq1uCVK9-X430rT-wJPjjFKO2vlVd0W',
  51: '1q7wX1WTsfRDokpnS_38ZX7IAVNmGDMpx',
  52: '15noJl8YWXeYMAB_ur2BPasMm4_Vbld1R',
  53: '1aYuupJOA8VIR40nil2LVk-_siOCgEeb-',
  54: '1OkazUL95Ohq6MjxwZO2asjJ2VXf_J4eN',
  55: '1hkVDW6-qxeYcuQR95UnHKgtoECM4QIRS',
  56: '1L32F2z4bOvLy_fukmy352xc6DkoPoxHX',
  57: '1Z8EA-8L-QMEKtOIkcArqbh1X1XYLVvLB',
  58: '1wzj4-bvDXq6g9_tK0ipbrilgvunRNbmE',
  59: '1di4rnr2vOix0-EQpUE2RdXRaWUYEjEj2',
  60: '133LAGO3ELs1pvblcTc7Gi_I4d6mGdljd',
};

/// The address the QR code opens for a bird.
String pdfUrl(int number) =>
    'https://drive.google.com/file/d/${pdfFileIds[number]}/view?usp=sharing';

/// A link that downloads the bird's PDF straight away.
String pdfDownloadUrl(int number) =>
    'https://drive.google.com/uc?export=download&id=${pdfFileIds[number]}';

/// With no web address, a QR code can hold a tiny web page written inside the
/// code itself. Phones do not open those (tested), so this stays off.
const qrAsPage = false;
