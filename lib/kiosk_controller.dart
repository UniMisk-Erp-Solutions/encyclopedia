// What the visitor has chosen: language, sort order, filters, favourites and
// the open tab. Every screen listens to one KioskController.

import 'package:material_ui/material_ui.dart';

import 'birds.dart';

enum KioskTab { home, explore, map, more }

class KioskController extends ChangeNotifier {
  bool _gujarati = false;
  bool _ascending = true;
  BirdFilter _filter = const BirdFilter();
  final Set<String> _favourites = {};
  KioskTab _tab = KioskTab.home;

  bool get gujarati => _gujarati;
  bool get ascending => _ascending;
  BirdFilter get filter => _filter;
  KioskTab get tab => _tab;

  /// English or Gujarati version of a piece of screen text.
  String t(String en, String gu) => _gujarati ? gu : en;

  List<Bird> get shownBirds => visibleBirds(_filter, ascending: _ascending);

  bool isFavourite(Bird bird) => _favourites.contains(bird.name.en);

  void setGujarati(bool value) {
    _gujarati = value;
    notifyListeners();
  }

  void toggleSort() {
    _ascending = !_ascending;
    notifyListeners();
  }

  void setFilter(BirdFilter value) {
    _filter = value;
    notifyListeners();
  }

  void toggleFavourite(Bird bird) {
    if (!_favourites.remove(bird.name.en)) _favourites.add(bird.name.en);
    notifyListeners();
  }

  void setTab(KioskTab value) {
    _tab = value;
    notifyListeners();
  }
}
