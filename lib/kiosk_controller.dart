// What the visitor has chosen: language, sort order, filters, search text
// and favourites. Every screen listens to one KioskController.

import 'package:material_ui/material_ui.dart';

import 'birds.dart';

class KioskController extends ChangeNotifier {
  bool _gujarati = false;
  bool _ascending = true;
  BirdFilter _filter = const BirdFilter();
  final Set<String> _favourites = {};
  String _query = '';

  bool get gujarati => _gujarati;
  bool get ascending => _ascending;
  BirdFilter get filter => _filter;

  /// What is typed in the search bar.
  String get query => _query;

  /// English or Gujarati version of a piece of screen text.
  String t(String en, String gu) => _gujarati ? gu : en;

  /// Birds after the filter, the search text and the sort order.
  List<Bird> get shownBirds {
    final q = _query.trim().toLowerCase();
    final list = visibleBirds(_filter, ascending: _ascending);
    if (q.isEmpty) return list;
    return list
        .where(
          (b) =>
              b.name.en.toLowerCase().contains(q) ||
              b.name.gu.contains(q) ||
              b.scientific.toLowerCase().contains(q),
        )
        .toList();
  }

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

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }
}
