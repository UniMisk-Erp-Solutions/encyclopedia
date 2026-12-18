// What the visitor has chosen (language, sort order, filters, search text)
// and the staff's layout setting. Every screen listens to one
// KioskController.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'birds.dart';
import 'prefs.dart';
import 'theme.dart';

class KioskController extends ChangeNotifier {
  bool _gujarati = false;
  bool _light = Kiosk.light;

  /// Set after each idle return to the home page: the birds are then in a
  /// new random order until the visitor sorts them.
  int? _shuffleSeed;
  bool _ascending = true;
  BirdFilter _filter = const BirdFilter();
  int _columns = 2;
  int _resets = 0;
  String _query = '';

  // Staged loading: the first cards show at once, the rest a little later.
  /// How many extra batches of cards have been added after the first rows.
  int _batches = 0;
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

  /// Counts the times the search box was touched, so the home page can
  /// scroll the box up above the keyboard.
  final searchFocused = ValueNotifier<int>(0);

  /// English or Gujarati version of a piece of screen text.
  String t(String en, String gu) => _gujarati ? gu : en;

  /// Cards built when the home page first appears: two rows, so 4 in the
  /// 2-column layout and 6 in the 3-column layout.
  int get firstCards => _columns * 2;

  /// True until the first batch after the first rows has been added.
  bool get stagedFirst => _batches == 0;

  /// Cards added each time the visitor scrolls near the end of the list.
  static int get batchSize => Kiosk.lite ? 6 : 12;

  /// Whether every bird is on the page yet.
  bool get restLoaded => firstCards + _batches * batchSize >= shownBirds.length;

  /// The birds to build now: the first two rows, then more in batches, so a
  /// list of 60 never builds 60 cards at once.
  List<Bird> get stagedBirds {
    final all = shownBirds;
    final limit = firstCards + _batches * batchSize;
    return limit >= all.length ? all : all.sublist(0, limit);
  }

  /// Starts the wait before the rest of the birds are added. They are added
  /// sooner when the visitor scrolls, opens a bird or searches.
  void startStaging() {
    _restTimer?.cancel();
    _batches = 0;
    _restTimer = Timer(_restDelay, loadRest);
  }

  /// Adds the next batch of birds to the page.
  void loadRest() {
    _restTimer?.cancel();
    if (restLoaded) return;
    _batches++;
    notifyListeners();
  }

  /// Like [loadRest], but after the bird sheet has finished sliding up, so
  /// the work does not slow the animation.
  void loadRestSoon() {
    if (_batches > 0) return;
    _restTimer?.cancel();
    _restTimer = Timer(const Duration(milliseconds: 700), loadRest);
  }

  @override
  void dispose() {
    searchFocused.dispose();
    _restTimer?.cancel();
    super.dispose();
  }

  /// Birds after the filter, the search text and the sort order.
  List<Bird> get shownBirds {
    final query = normalizeSearch(_query);
    final list = visibleBirds(
      _filter,
      ascending: _ascending,
      shuffleSeed: _ascending ? _shuffleSeed : null,
    );
    if (query.isEmpty) return list;
    // Only birds with the typed letters in a row in a name; the chosen sort
    // order is kept.
    return [
      for (final b in list)
        if (b.matchesName(query)) b,
    ];
  }

  bool _searchFocus = false;

  /// Whether the search box has the cursor.
  void setSearchFocus(bool value) {
    if (_searchFocus == value) return;
    _searchFocus = value;
    notifyListeners();
  }

  /// The app's own Gujarati keyboard is on screen: the language is Gujarati
  /// and the search box has the cursor. (English uses the phone's keyboard.)
  bool get gujaratiKeyboard => _searchFocus && _gujarati;

  void setGujarati(bool value) {
    _gujarati = value;
    notifyListeners();
  }

  /// The light theme, chosen in staff settings.
  bool get light => _light;

  void setLight(bool value) {
    if (_light == value) return;
    _light = value;
    Kiosk.light = value;
    Prefs.saveLight(value);
    notifyListeners();
  }

  void setColumns(int value) {
    _columns = value;
    notifyListeners();
  }

  /// How many times the sort button was pressed; the button's arrow turns a
  /// half turn each time, always the same way.
  int sortTaps = 0;

  void toggleSort() {
    // From the shuffled order the first tap gives A–Z.
    if (_shuffleSeed != null) {
      _shuffleSeed = null;
    } else {
      _ascending = !_ascending;
      sortTaps++;
    }
    if (_batches < 1) _batches = 1;
    notifyListeners();
  }

  void setFilter(BirdFilter value) {
    _filter = value;
    if (_batches < 1) _batches = 1;
    notifyListeners();
  }

  /// Clears what the last visitor did: search, filters and sort order. The
  /// language and the staff's column choice are kept.
  /// The Home button: like the idle return (search, filters and sort cleared,
  /// back to the top) but the bird order is not reshuffled.
  void goHome() => resetToHome(shuffle: false);

  void resetToHome({bool shuffle = true}) {
    _query = '';
    _filter = const BirdFilter();
    _ascending = true;
    sortTaps = 0;
    // Shuffle for the next visitor. If the rest of the birds are already on
    // the page they stay, so the new order shows at once with no loading.
    if (shuffle) _shuffleSeed = DateTime.now().microsecondsSinceEpoch;
    _resets++;
    if (_batches == 0) startStaging();
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    if (_batches < 1) _batches = 1;
    notifyListeners();
  }
}
