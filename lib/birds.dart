// The bird model and the values the Filter sheet offers. The 60 birds
// themselves are in birds_data.dart, generated from the staff's Excel sheet.
//
// Every text has an English and a Gujarati version (translated in
// tool/gujarati.py). Scientific names stay in Latin. Please have the Gujarati
// read by the sanctuary staff before the kiosk goes live.

import 'dart:math';

import 'birds_data.dart';

class Label {
  const Label(this.en, this.gu);

  /// Text that has no Gujarati yet: shows the same in both languages.
  const Label.same(String text) : en = text, gu = text;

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
  europe(Label('Europe', 'યુરોપ')),
  northernEurasia(Label('Northern Eurasia', 'ઉત્તર યુરેશિયા'));

  const Origin(this.label);
  final Label label;
}

/// When the bird arrives at Nal Sarovar.
enum Season {
  monsoon(Label('Arrives Jul–Sep', 'જુલાઈ–સપ્ટે આવે')),
  postMonsoon(Label('Arrives in October', 'ઑક્ટોબરમાં આવે')),
  winter(Label('Arrives Nov–Dec', 'નવે–ડિસે આવે')),
  allYear(Label('All year', 'આખું વર્ષ'));

  const Season(this.label);
  final Label label;
}

/// What the bird mainly eats.
enum Diet {
  carnivore(Label('Meat & fish', 'માંસ અને માછલી')),
  insectivore(Label('Insects & small animals', 'જીવજંતુ અને નાનાં પ્રાણી')),
  herbivore(Label('Plants', 'વનસ્પતિ')),
  omnivore(Label('Anything (omnivore)', 'સર્વભક્ષી'));

  const Diet(this.label);
  final Label label;
}

/// IUCN Red List category: how close the species is to extinction.
enum Conservation {
  leastConcern(Label('Least Concern', 'ઓછી ચિંતા')),
  nearThreatened(Label('Near Threatened', 'જોખમની નજીક')),
  vulnerable(Label('Vulnerable', 'સંવેદનશીલ'));

  const Conservation(this.label);
  final Label label;
}

class Bird {
  const Bird({
    required this.name,
    required this.scientific,
    required this.scientificGu,
    required this.status,
    required this.origins,
    required this.seasons,
    required this.diet,
    required this.conservation,
    required this.about,
    required this.arrives,
    required this.funFact,
    required this.startMonth,
    required this.startLocation,
    required this.distance,
    required this.dietText,
    required this.conservationText,
    required this.trend,
    required this.population,
    required this.size,
    required this.weight,
    required this.breeding,
    required this.mating,
    required this.habitat,
    required this.reason,
    required this.flyingRange,
    required this.activity,
    required this.foraging,
    required this.social,
    required this.nest,
    required this.role,
    required this.bestTime,
    required this.photo,
    this.audio,
    this.indiaPlace,
  });

  final Label name;
  final String scientific;

  /// The scientific name written in Gujarati letters.
  final String scientificGu;
  final Status status;
  final List<Origin> origins;
  final List<Season> seasons;
  final Diet diet;
  final Conservation conservation;
  final Label about;

  /// When it arrives at Nal Sarovar, e.g. "October" or "Present all year".
  final Label arrives;

  /// One short fact for the Fun Facts card.
  final Label funFact;

  /// When it leaves its breeding area, where from, and how far.
  final Label startMonth;
  final Label startLocation;
  final Label distance;

  /// Full texts from the sheet.
  final Label dietText;
  final Label conservationText;
  final Label trend;
  final Label population;

  /// Body size, weight, breeding and mating seasons, and preferred habitat.
  final Label size;
  final Label weight;
  final Label breeding;
  final Label mating;
  final Label habitat;

  /// Likely reason the bird uses Nal Sarovar (shown as "coming to").
  final Label reason;

  /// Approximate flying speed range, e.g. "approx. 60–80 km/h".
  final Label flyingRange;

  /// Behaviour: when it is active, how it feeds, how it lives with others, its
  /// nest and eggs, its role in the wetland and the best time to see it.
  final Label activity;
  final Label foraging;
  final Label social;
  final Label nest;
  final Label role;
  final Label bestTime;

  /// The scientific name in the language being read.
  String scientificOf(bool gujarati) => gujarati ? scientificGu : scientific;

  /// Picture and bird call, under assets/. The call is missing for a few.
  final String photo;
  final String? audio;

  /// For a bird that comes from India: the place, e.g. "Great Rann of Kutch".
  /// Shown in Comes From as "Great Rann of Kutch, India".
  final Label? indiaPlace;

  /// The bird's number in the sheet, taken from its picture name.
  int get number =>
      int.parse(RegExp(r'(\d+)\.webp').firstMatch(photo)!.group(1)!);
}

/// Search text with the differences people do not mean removed: capitals,
/// apostrophes, hyphens, extra spaces and the invisible joiner marks some
/// Gujarati keyboards add. "Baillon's" and "baillons" are the same.
String normalizeSearch(String s) => s
    .toLowerCase()
    .replaceAll(RegExp("[\u2019'`\u00b4\u200b\u200c\u200d]"), '')
    .replaceAll(RegExp(r'[-\u2013_/.,()]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

final _names = Expando<List<String>>('names');

extension BirdSearch on Bird {
  /// The three names a search can match, each on its own: the English name,
  /// the Gujarati name and the scientific name.
  List<String> get _nameTexts => _names[this] ??= [
    normalizeSearch(name.en),
    normalizeSearch(name.gu),
    normalizeSearch(scientific),
    normalizeSearch(scientificGu),
  ];

  /// True when [query] (already put through [normalizeSearch]) appears as one
  /// unbroken run of characters inside one of the names. "abc" finds a name
  /// with "abc" in it, not a name that has an a, a b and a c in different
  /// places. Only names are searched, not the other details.
  bool matchesName(String query) => _nameTexts.any((t) => t.contains(query));
}

/// The choices made in the Filter sheet. Within one group any ticked value
/// matches; across groups every group must match.
class BirdFilter {
  const BirdFilter({
    this.origins = const {},
    this.seasons = const {},
    this.statuses = const {},
    this.diets = const {},
    this.conservation = const {},
  });

  final Set<Origin> origins;
  final Set<Season> seasons;
  final Set<Status> statuses;
  final Set<Diet> diets;
  final Set<Conservation> conservation;

  int get count =>
      origins.length +
      seasons.length +
      statuses.length +
      diets.length +
      conservation.length;

  bool matches(Bird bird) =>
      (origins.isEmpty || bird.origins.any(origins.contains)) &&
      (seasons.isEmpty || bird.seasons.any(seasons.contains)) &&
      (statuses.isEmpty || statuses.contains(bird.status)) &&
      (diets.isEmpty || diets.contains(bird.diet)) &&
      (conservation.isEmpty || conservation.contains(bird.conservation));

  BirdFilter copyWith({
    Set<Origin>? origins,
    Set<Season>? seasons,
    Set<Status>? statuses,
    Set<Diet>? diets,
    Set<Conservation>? conservation,
  }) => BirdFilter(
    origins: origins ?? this.origins,
    seasons: seasons ?? this.seasons,
    statuses: statuses ?? this.statuses,
    diets: diets ?? this.diets,
    conservation: conservation ?? this.conservation,
  );
}

/// Birds after filtering, sorted by English name.
/// With a [shuffleSeed] the birds come in a random order (the same for the
/// same seed) instead of sorted.
List<Bird> visibleBirds(
  BirdFilter filter, {
  required bool ascending,
  int? shuffleSeed,
}) {
  final list = birds.where(filter.matches).toList()
    ..sort((a, b) => a.name.en.compareTo(b.name.en));
  if (shuffleSeed != null) return list..shuffle(Random(shuffleSeed));
  return ascending ? list : list.reversed.toList();
}
