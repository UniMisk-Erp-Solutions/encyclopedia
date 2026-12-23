// Remembers the theme between runs. Android keeps it in the app's
// SharedPreferences through a small native channel (see MainActivity), so no
// plugin is needed. Anywhere else (tests, desktop) the calls do nothing.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

import 'device_hint.dart';
import 'theme_store.dart';

abstract final class Prefs {
  static const _channel = MethodChannel('kiosk/prefs');

  /// True if the light theme was chosen the last time the app ran.
  static Future<bool> loadLight() async {
    if (kIsWeb) return loadStoredLight() ?? false;
    try {
      return await _channel.invokeMethod<bool>('getLight') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// True on a phone with about 4 GB of memory or less.
  static Future<bool> isLowEnd() async {
    if (kIsWeb) {
      final q = Uri.base.queryParameters;
      // ?lite=1 or ?graphics=low force low graphics; ?lite=0 or
      // ?graphics=high force full graphics; otherwise judge the device.
      if (q['lite'] == '1' || q['graphics'] == 'low') return true;
      if (q['lite'] == '0' || q['graphics'] == 'high') return false;
      return looksLowEnd();
    }
    try {
      return await _channel.invokeMethod<bool>('isLowEnd') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> saveLight(bool value) async {
    if (kIsWeb) {
      storeLight(value);
      return;
    }
    try {
      await _channel.invokeMethod<void>('setLight', value);
    } catch (_) {}
  }
}
