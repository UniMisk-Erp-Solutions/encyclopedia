// Bird data and the values the Filter sheet offers. Edit this file to add or
// change birds.
//
// Please have the Gujarati text, the origins, seasons and habitats checked by
// the sanctuary staff before the kiosk goes live: they are drafts.

import 'package:flutter/painting.dart';

import 'art.dart';

class Label {
  const Label(this.en, this.gu);

  final String en;
  final String gu;

  String of(bool gujarati) => gujarati ? gu : en;
}

/// Whether a bird lives here all year or visits.
enum Status {
  migratory(Label('Migratory', 'સ્થળાંતરી')),
  resident(Label('Resident', 'સ્થાનિક'));

  const Status(this.label);
  final Label label;
}

/// Where the bird comes from (for migrants, where it breeds).
enum Origin {
  india(Label('India', 'ભારત')),
  centralAsia(Label('Central Asia', 'મધ્ય એશિયા')),
  siberia(Label('Siberia', 'સાઇબિરીયા')),
  europe(Label('Europe', 'યુરોપ'));

  const Origin(this.label);
  final Label label;
}

/// When the bird can be seen at Nal Sarovar.
enum Season {
  winter(Label('Winter (Nov–Feb)', 'શિયાળો (નવે–ફેબ્રુ)')),
  summer(Label('Summer (Mar–Jun)', 'ઉનાળો (માર્ચ–જૂન)')),
  monsoon(Label('Monsoon (Jul–Oct)', 'ચોમાસું (જુલાઈ–ઑક્ટો)')),
  allYear(Label('All year', 'આખું વર્ષ'));

  const Season(this.label);
  final Label label;
}

enum Habitat {
  shallowWater(Label('Shallow water', 'છીછરું પાણી')),
  openWater(Label('Open water', 'ખુલ્લું પાણી')),
  marsh(Label('Marsh & reeds', 'કળણ અને બરુ')),
  grassland(Label('Grassland & fields', 'ઘાસનાં મેદાન અને ખેતરો'));

  const Habitat(this.label);
  final Label label;
}

class Bird {
  const Bird({
    required this.name,
    required this.scientific,
    required this.status,
    required this.origins,
    required this.seasons,
    required this.habitats,
    required this.about,
    required this.months,
    required this.funFact,
    required this.look,
    this.photo,
  });

  final Label name;
  final String scientific;
  final Status status;
  final List<Origin> origins;
  final List<Season> seasons;
  final List<Habitat> habitats;
  final Label about;

  /// When it is at Nal Sarovar, e.g. "Oct – Apr" or "All year".
  final Label months;

  /// One short fact for the Fun Facts card.
  final Label funFact;

  /// How the painted placeholder picture looks.
  final BirdLook look;

  /// Optional photo, e.g. 'assets/birds/flamingo.jpg'. When set (and listed
  /// under `assets:` in pubspec.yaml) it replaces the painted picture.
  final String? photo;

  /// A bird that stays all year is seen in every season.
  bool seenIn(Season season) =>
      seasons.contains(season) || seasons.contains(Season.allYear);
}

/// The choices made in the Filter sheet. Within one group any ticked value
/// matches; across groups every group must match.
class BirdFilter {
  const BirdFilter({
    this.origins = const {},
    this.seasons = const {},
    this.statuses = const {},
    this.habitats = const {},
  });

  final Set<Origin> origins;
  final Set<Season> seasons;
  final Set<Status> statuses;
  final Set<Habitat> habitats;

  int get count =>
      origins.length + seasons.length + statuses.length + habitats.length;

  bool matches(Bird bird) =>
      (origins.isEmpty || bird.origins.any(origins.contains)) &&
      (seasons.isEmpty ||
          seasons.any(
            (s) => s == Season.allYear
                ? bird.seasons.contains(Season.allYear)
                : bird.seenIn(s),
          )) &&
      (statuses.isEmpty || statuses.contains(bird.status)) &&
      (habitats.isEmpty || bird.habitats.any(habitats.contains));

  BirdFilter copyWith({
    Set<Origin>? origins,
    Set<Season>? seasons,
    Set<Status>? statuses,
    Set<Habitat>? habitats,
  }) => BirdFilter(
    origins: origins ?? this.origins,
    seasons: seasons ?? this.seasons,
    statuses: statuses ?? this.statuses,
    habitats: habitats ?? this.habitats,
  );
}

/// Birds after filtering, sorted by English name.
List<Bird> visibleBirds(BirdFilter filter, {required bool ascending}) {
  final list = birds.where(filter.matches).toList()
    ..sort((a, b) => a.name.en.compareTo(b.name.en));
  return ascending ? list : list.reversed.toList();
}

const birds = <Bird>[
  Bird(
    name: Label('Flamingo', 'સુરખાબ'),
    scientific: 'Phoenicopterus roseus',
    status: Status.migratory,
    origins: [Origin.india, Origin.centralAsia],
    seasons: [Season.winter],
    habitats: [Habitat.shallowWater],
    about: Label(
      'A tall pink-and-white bird that filters food from shallow water.',
      'ગુલાબી-સફેદ રંગનું ઊંચું પક્ષી, જે છીછરા પાણીમાંથી ખોરાક ગાળે છે.',
    ),
    months: Label('Oct – Apr', 'ઑક્ટો – એપ્રિલ'),
    funFact: Label(
      'Their pink colour comes from carotenoid pigments in their diet!',
      'તેમનો ગુલાબી રંગ ખોરાકમાંના કેરોટીનોઇડ રંગદ્રવ્યોમાંથી આવે છે!',
    ),
    look: BirdLook(
      scene: Color(0xFF7E8A6A),
      body: Color(0xFFF3B3BE),
      wing: Color(0xFFE5677F),
      neck: Color(0xFFF3B3BE),
      head: Color(0xFFF6C3CB),
      bill: Color(0xFF2B2424),
      legs: Color(0xFFE88A9C),
      bodyCenter: Offset(0.40, 0.48),
      bodyRadius: Size(0.17, 0.085),
      bodyTilt: -0.18,
      neckStart: Offset(0.53, 0.45),
      neckCtrl1: Offset(0.72, 0.40),
      neckCtrl2: Offset(0.52, 0.18),
      headCenter: Offset(0.66, 0.17),
      headRadius: 0.032,
      neckWidth: 0.03,
      billLength: 0.075,
      billAngle: 1.15,
      legTop: 0.54,
      legBottom: 0.86,
      tailLength: 0.05,
    ),
  ),
  Bird(
    name: Label('Painted Stork', 'ઢોંક'),
    scientific: 'Mycteria leucocephala',
    status: Status.resident,
    origins: [Origin.india],
    seasons: [Season.allYear],
    habitats: [Habitat.marsh],
    about: Label(
      'A stork with a yellow bill and pink feathers near the tail.',
      'પીળી ચાંચ અને પૂંછડી પાસે ગુલાબી પીંછાંવાળું પક્ષી.',
    ),
    months: Label('All year', 'આખું વર્ષ'),
    funFact: Label(
      'It sweeps its half-open bill through the water and snaps it shut on fish.',
      'તે અડધી ખુલ્લી ચાંચ પાણીમાં ફેરવે છે અને માછલી અડતાં જ બંધ કરી દે છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF7C8A5C),
      body: Color(0xFFF0EBE2),
      wing: Color(0xFF242322),
      neck: Color(0xFFF0EBE2),
      head: Color(0xFFE9A07A),
      bill: Color(0xFFE9A43C),
      legs: Color(0xFFD99A8A),
      bodyCenter: Offset(0.46, 0.47),
      bodyRadius: Size(0.18, 0.095),
      bodyTilt: 0.08,
      neckStart: Offset(0.58, 0.42),
      neckCtrl1: Offset(0.63, 0.37),
      neckCtrl2: Offset(0.61, 0.30),
      headCenter: Offset(0.62, 0.25),
      headRadius: 0.038,
      neckWidth: 0.04,
      billLength: 0.15,
      billAngle: 0.8,
      billWidth: 0.032,
      legTop: 0.55,
      legBottom: 0.88,
      tailLength: 0.04,
      facingLeft: true,
    ),
  ),
  Bird(
    name: Label('Northern Shoveler', 'ગયણો'),
    scientific: 'Spatula clypeata',
    status: Status.migratory,
    origins: [Origin.siberia, Origin.europe],
    seasons: [Season.winter],
    habitats: [Habitat.openWater, Habitat.shallowWater],
    about: Label(
      'A duck with a broad, spoon-shaped bill.',
      'ચમચા જેવી પહોળી ચાંચવાળું બતક.',
    ),
    months: Label('Oct – Mar', 'ઑક્ટો – માર્ચ'),
    funFact: Label(
      'Its spoon-shaped bill has comb-like edges that sieve tiny food from water.',
      'તેની ચમચા જેવી ચાંચની કાંસકા જેવી ધાર પાણીમાંથી ઝીણો ખોરાક ગાળે છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF6B7A62),
      body: Color(0xFFEDE7DC),
      wing: Color(0xFF9C4A2A),
      neck: Color(0xFF1F5A45),
      head: Color(0xFF1F5A45),
      bill: Color(0xFF1E1E1E),
      legs: Color(0xFFE08A40),
      bodyCenter: Offset(0.52, 0.60),
      bodyRadius: Size(0.25, 0.09),
      neckStart: Offset(0.33, 0.57),
      neckCtrl1: Offset(0.30, 0.55),
      neckCtrl2: Offset(0.28, 0.53),
      headCenter: Offset(0.26, 0.51),
      headRadius: 0.058,
      neckWidth: 0.07,
      billLength: 0.09,
      billAngle: 2.95,
      billWidth: 0.04,
      tailLength: 0.04,
      swims: true,
    ),
  ),
  Bird(
    name: Label('Black-winged Stilt', 'ગજપાંઉ'),
    scientific: 'Himantopus himantopus',
    status: Status.resident,
    origins: [Origin.india],
    seasons: [Season.allYear],
    habitats: [Habitat.shallowWater],
    about: Label(
      'A slim black-and-white wader with very long pink legs.',
      'ખૂબ લાંબા ગુલાબી પગવાળું પાતળું કાળું-સફેદ પક્ષી.',
    ),
    months: Label('All year', 'આખું વર્ષ'),
    funFact: Label(
      'For its size, it has some of the longest legs of any bird.',
      'તેના કદના પ્રમાણમાં તેના પગ પક્ષીઓમાં સૌથી લાંબા પગમાંના છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF8A8A6A),
      body: Color(0xFFF2EFEA),
      wing: Color(0xFF1A1A1A),
      neck: Color(0xFFF2EFEA),
      head: Color(0xFFF2EFEA),
      bill: Color(0xFF151515),
      legs: Color(0xFFE47E8E),
      bodyCenter: Offset(0.48, 0.42),
      bodyRadius: Size(0.15, 0.06),
      bodyTilt: -0.12,
      neckStart: Offset(0.60, 0.40),
      neckCtrl1: Offset(0.64, 0.37),
      neckCtrl2: Offset(0.65, 0.35),
      headCenter: Offset(0.67, 0.33),
      headRadius: 0.032,
      neckWidth: 0.035,
      billLength: 0.11,
      billAngle: 0.3,
      billWidth: 0.012,
      legTop: 0.46,
      legBottom: 0.90,
      legWidth: 0.008,
      tailLength: 0.03,
    ),
  ),
  Bird(
    name: Label('Sarus Crane', 'સારસ'),
    scientific: 'Antigone antigone',
    status: Status.resident,
    origins: [Origin.india],
    seasons: [Season.allYear],
    habitats: [Habitat.marsh, Habitat.grassland],
    about: Label(
      'A very tall grey crane with a red head, often seen in pairs.',
      'લાલ માથાવાળું ખૂબ ઊંચું રાખોડી પક્ષી, ઘણીવાર જોડીમાં દેખાય છે.',
    ),
    months: Label('All year', 'આખું વર્ષ'),
    funFact: Label(
      'The tallest flying bird in the world. Pairs stay together for life.',
      'દુનિયાનું સૌથી ઊંચું ઊડતું પક્ષી. જોડી આખી જિંદગી સાથે રહે છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF7A8460),
      body: Color(0xFFA3A8AC),
      wing: Color(0xFF7D8388),
      neck: Color(0xFFA3A8AC),
      head: Color(0xFFC8433A),
      bill: Color(0xFF5A5A50),
      legs: Color(0xFFC09088),
      bodyCenter: Offset(0.45, 0.52),
      bodyRadius: Size(0.17, 0.095),
      bodyTilt: -0.05,
      neckStart: Offset(0.56, 0.46),
      neckCtrl1: Offset(0.61, 0.38),
      neckCtrl2: Offset(0.61, 0.25),
      headCenter: Offset(0.62, 0.18),
      headRadius: 0.034,
      neckWidth: 0.034,
      billLength: 0.085,
      billAngle: 0.35,
      legTop: 0.58,
      legBottom: 0.90,
      tailLength: 0.06,
    ),
  ),
  Bird(
    name: Label('Common Crane', 'કુંજ'),
    scientific: 'Grus grus',
    status: Status.migratory,
    origins: [Origin.centralAsia, Origin.siberia],
    seasons: [Season.winter],
    habitats: [Habitat.grassland],
    about: Label(
      'A grey crane that visits in winter in large flocks.',
      'શિયાળામાં મોટા ટોળામાં આવતું રાખોડી પક્ષી.',
    ),
    months: Label('Oct – Mar', 'ઑક્ટો – માર્ચ'),
    funFact: Label(
      'Flocks fly thousands of kilometres, calling loudly as they go.',
      'ટોળાં હજારો કિલોમીટર ઊડે છે અને ઊડતાં ઊડતાં મોટેથી બોલે છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF8C8660),
      body: Color(0xFF8F969C),
      wing: Color(0xFF5E6368),
      neck: Color(0xFF2B2B2B),
      head: Color(0xFF2B2B2B),
      bill: Color(0xFF4A4A40),
      legs: Color(0xFF3A3A36),
      bodyCenter: Offset(0.45, 0.52),
      bodyRadius: Size(0.16, 0.09),
      bodyTilt: -0.08,
      neckStart: Offset(0.56, 0.47),
      neckCtrl1: Offset(0.62, 0.40),
      neckCtrl2: Offset(0.63, 0.27),
      headCenter: Offset(0.65, 0.20),
      headRadius: 0.03,
      neckWidth: 0.03,
      billLength: 0.075,
      billAngle: 0.45,
      legTop: 0.58,
      legBottom: 0.90,
      tailLength: 0.07,
      facingLeft: true,
    ),
  ),
  Bird(
    name: Label('Great White Pelican', 'પેણ'),
    scientific: 'Pelecanus onocrotalus',
    status: Status.migratory,
    origins: [Origin.europe, Origin.centralAsia],
    seasons: [Season.winter],
    habitats: [Habitat.openWater],
    about: Label(
      'A large white water bird with a long bill and a throat pouch.',
      'લાંબી ચાંચ અને ગળે કોથળીવાળું મોટું સફેદ જળપક્ષી.',
    ),
    months: Label('Oct – Mar', 'ઑક્ટો – માર્ચ'),
    funFact: Label(
      'Its stretchy throat pouch scoops up fish along with litres of water.',
      'તેની ગળાની ખેંચાતી કોથળી પાણી સાથે માછલીઓ ઉપાડી લે છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF627464),
      body: Color(0xFFF2EEE8),
      wing: Color(0xFFD6CFC4),
      neck: Color(0xFFF2EEE8),
      head: Color(0xFFF2EEE8),
      bill: Color(0xFFE9B84A),
      legs: Color(0xFFE8A050),
      bodyCenter: Offset(0.44, 0.60),
      bodyRadius: Size(0.24, 0.11),
      neckStart: Offset(0.60, 0.54),
      neckCtrl1: Offset(0.66, 0.48),
      neckCtrl2: Offset(0.65, 0.40),
      headCenter: Offset(0.66, 0.36),
      headRadius: 0.05,
      neckWidth: 0.06,
      billLength: 0.21,
      billAngle: 0.6,
      billWidth: 0.045,
      tailLength: 0.03,
      swims: true,
    ),
  ),
  Bird(
    name: Label('Northern Pintail', 'સિંગપર'),
    scientific: 'Anas acuta',
    status: Status.migratory,
    origins: [Origin.siberia, Origin.europe],
    seasons: [Season.winter],
    habitats: [Habitat.openWater],
    about: Label(
      'A winter duck; the male has a long, pointed tail.',
      'શિયાળુ બતક; નરની પૂંછડી લાંબી અને અણીદાર હોય છે.',
    ),
    months: Label('Oct – Mar', 'ઑક્ટો – માર્ચ'),
    funFact: Label(
      'The male\'s long, pointed tail gives this duck its name.',
      'નરની લાંબી, અણીદાર પૂંછડી પરથી આ બતકનું નામ પડ્યું છે.',
    ),
    look: BirdLook(
      scene: Color(0xFF66786A),
      body: Color(0xFFCAC7C0),
      wing: Color(0xFF6C6A66),
      neck: Color(0xFFF2EEE6),
      head: Color(0xFF6B4A32),
      bill: Color(0xFF50606A),
      legs: Color(0xFF606060),
      bodyCenter: Offset(0.50, 0.61),
      bodyRadius: Size(0.22, 0.08),
      neckStart: Offset(0.34, 0.58),
      neckCtrl1: Offset(0.31, 0.53),
      neckCtrl2: Offset(0.30, 0.49),
      headCenter: Offset(0.29, 0.45),
      headRadius: 0.05,
      neckWidth: 0.045,
      billLength: 0.065,
      billAngle: 2.95,
      billWidth: 0.025,
      tailLength: 0.16,
      swims: true,
    ),
  ),
];
