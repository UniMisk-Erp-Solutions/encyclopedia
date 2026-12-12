// Bird and category data. Edit this file to add or change birds.
// Please have the Gujarati text checked before the kiosk goes live.

class Label {
  const Label(this.en, this.gu);

  final String en;
  final String gu;

  String of(bool gujarati) => gujarati ? gu : en;
}

enum Category {
  all(Label('All birds', 'બધા પક્ષી')),
  flamingos(Label('Flamingos', 'સુરખાબ')),
  cranes(Label('Cranes', 'સારસ-કુંજ')),
  pelicans(Label('Pelicans', 'પેણ')),
  ducks(Label('Ducks', 'બતક')),
  storks(Label('Storks', 'ઢોંક'));

  const Category(this.label);

  final Label label;
}

class Bird {
  const Bird(this.name, this.category, this.about);

  final Label name;
  final Category category;
  final Label about;
}

const birds = <Bird>[
  Bird(
    Label('Greater Flamingo', 'સુરખાબ'),
    Category.flamingos,
    Label(
      'A tall pink-and-white bird that filters food from shallow water.',
      'ગુલાબી-સફેદ રંગનું ઊંચું પક્ષી, જે છીછરા પાણીમાંથી ખોરાક ગાળે છે.',
    ),
  ),
  Bird(
    Label('Sarus Crane', 'સારસ'),
    Category.cranes,
    Label(
      'A very tall grey crane with a red head, often seen in pairs.',
      'લાલ માથાવાળું ખૂબ ઊંચું રાખોડી પક્ષી, ઘણીવાર જોડીમાં દેખાય છે.',
    ),
  ),
  Bird(
    Label('Great White Pelican', 'પેણ'),
    Category.pelicans,
    Label(
      'A large white water bird with a long bill and a throat pouch.',
      'લાંબી ચાંચ અને ગળે કોથળીવાળું મોટું સફેદ જળપક્ષી.',
    ),
  ),
  Bird(
    Label('Common Crane', 'કુંજ'),
    Category.cranes,
    Label(
      'A grey crane that visits in winter in large flocks.',
      'શિયાળામાં મોટા ટોળામાં આવતું રાખોડી પક્ષી.',
    ),
  ),
  Bird(
    Label('Northern Pintail', 'સિંગપર'),
    Category.ducks,
    Label(
      'A winter duck; the male has a long, pointed tail.',
      'શિયાળુ બતક; નરની પૂંછડી લાંબી અને અણીદાર હોય છે.',
    ),
  ),
  Bird(
    Label('Northern Shoveler', 'ગયણો'),
    Category.ducks,
    Label(
      'A duck with a broad, spoon-shaped bill.',
      'ચમચા જેવી પહોળી ચાંચવાળું બતક.',
    ),
  ),
  Bird(
    Label('Painted Stork', 'ઢોંક'),
    Category.storks,
    Label(
      'A stork with a yellow bill and pink feathers near the tail.',
      'પીળી ચાંચ અને પૂંછડી પાસે ગુલાબી પીંછાંવાળું પક્ષી.',
    ),
  ),
];
