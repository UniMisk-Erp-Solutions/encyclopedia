// What the visitor has chosen (language, sort order, filters, search text)
// and the staff's layout setting. Every screen listens to one
// KioskController.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'birds.dart';

class KioskController extends ChangeNotifier {
  bool _gujarati = false;
  bool _ascending = true;
  BirdFilter _filter = const BirdFilter();
  int _columns = 2;
  int _resets = 0;
  String _query = '';

  // Staged loading: the first cards show at once, the rest a little later.
  bool _restLoaded = false;
  Timer? _restTimer;

  /// How long after the app opens (or after the idle reset) the rest of the
  /// birds are added if nobody has scrolled or opened a bird yet.
  static const _restDelay = Duration(seconds: 3);

  bool get gujarati => _gujarati;
  bool get ascending => _ascending;
  BirdFilter get filter => _filter;

  /// Goes up each time the kiosk returns to the home page after being idle;
  /// the home screen scrolls back to the top when it changes.
  int get resets => _resets;

  /// Bird cards per row (2 or 3), set in staff settings.
  int get columns => _columns;

  /// What is typed in the search bar.
  String get query => _query;

  /// English or Gujarati version of a piece of screen text.
  String t(String en, String gu) => _gujarati ? gu : en;

  /// Cards built when the home page first appears: two rows, so 4 in the
  /// 2-column layout and 6 in the 3-column layout.
  int get firstCards => _columns * 2;

  /// Whether every bird is on the page yet.
  bool get restLoaded => _restLoaded;

  /// The birds to build now: the first two rows until the rest are loaded.
  List<Bird> get stagedBirds {
    final all = shownBirds;
    if (_restLoaded || all.length <= firstCards) return all;
    return all.sublist(0, firstCards);
  }

  /// Starts the wait before the rest of the birds are added. They are added
  /// sooner when the visitor scrolls, opens a bird or searches.
  void startStaging() {
    _restTimer?.cancel();
    _restLoaded = false;
    _restTimer = Timer(_restDelay, loadRest);
  }

  /// Adds the rest of the birds to the page.
  void loadRest() {
    _restTimer?.cancel();
    if (_restLoaded) return;
    _restLoaded = true;
    notifyListeners();
  }

  /// Like [loadRest], but after the bird sheet has finished sliding up, so
  /// the work does not slow the animation.
  void loadRestSoon() {
    if (_restLoaded) return;
    _restTimer?.cancel();
    _restTimer = Timer(const Duration(milliseconds: 700), loadRest);
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }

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

  void setGujarati(bool value) {
    _gujarati = value;
    notifyListeners();
  }

  void setColumns(int value) {
    _columns = value;
    notifyListeners();
  }

  void toggleSort() {
    _ascending = !_ascending;
    _restLoaded = true;
    notifyListeners();
  }

  void setFilter(BirdFilter value) {
    _filter = value;
    _restLoaded = true;
    notifyListeners();
  }

  /// Clears what the last visitor did: search, filters and sort order. The
  /// language and the staff's column choice are kept.
  void resetToHome() {
    _query = '';
    _filter = const BirdFilter();
    _ascending = true;
    _resets++;
    startStaging();
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    _restLoaded = true;
    notifyListeners();
  }
}
