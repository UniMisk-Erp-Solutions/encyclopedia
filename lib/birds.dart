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
    required this.photo,
    this.audio,
  });

  final Label name;
  final String scientific;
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

  /// Picture and bird call, under assets/. The call is missing for a few.
  final String photo;
  final String? audio;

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

final _primary = Expando<String>('primary');
final _secondary = Expando<String>('secondary');

extension BirdSearch on Bird {
  /// What a search matches first: the names in both languages.
  String get _primaryText =>
      _primary[this] ??= normalizeSearch('${name.en} ${name.gu} $scientific');

  /// Other things a visitor may type: winter or resident, Europe, habitat...
  String get _secondaryText => _secondary[this] ??= normalizeSearch(
    [
      status.label.en,
      status.label.gu,
      arrives.en,
      arrives.gu,
      startLocation.en,
      startLocation.gu,
      for (final o in origins) ...[o.label.en, o.label.gu],
      dietText.en,
      dietText.gu,
      habitat.en,
      habitat.gu,
    ].join(' '),
  );

  /// 0 when every word is in the name, 1 when every word is somewhere in the
  /// bird's details, null when some word matches nothing.
  int? searchRank(List<String> words) {
    final p = _primaryText;
    final pNoSpace = p.replaceAll(' ', '');
    final both = '$p $_secondaryText';
    var inName = true;
    for (final w in words) {
      final nameHit = p.contains(w) || pNoSpace.contains(w.replaceAll(' ', ''));
      if (!nameHit) {
        inName = false;
        if (!both.contains(w)) return null;
      }
    }
    return inName ? 0 : 1;
  }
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
