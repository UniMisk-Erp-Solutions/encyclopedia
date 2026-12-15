// Remembers the theme between runs. Android keeps it in the app's
// SharedPreferences through a small native channel (see MainActivity), so no
// plugin is needed. Anywhere else (tests, desktop) the calls do nothing.

import 'package:flutter/services.dart';

abstract final class Prefs {
  static const _channel = MethodChannel('kiosk/prefs');

  /// True if the light theme was chosen the last time the app ran.
  static Future<bool> loadLight() async {
    try {
      return await _channel.invokeMethod<bool>('getLight') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// True on a phone with about 4 GB of memory or less.
  static Future<bool> isLowEnd() async {
    try {
      return await _channel.invokeMethod<bool>('isLowEnd') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> saveLight(bool value) async {
    try {
      await _channel.invokeMethod<void>('setLight', value);
    } catch (_) {}
  }
}
