// Plays the bird call. A small native player (MediaPlayer in MainActivity)
// reads the clip straight from the app's assets, so no plugin is needed and
// it works offline. Only one call plays at a time and nothing is loaded
// until the visitor taps play.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class BirdAudio extends ChangeNotifier {
  BirdAudio._() {
    _channel.setMethodCallHandler((call) async {
      // The clip finished, or the app went to the background.
      if (call.method == 'completed' && _playing != null) {
        _playing = null;
        notifyListeners();
      }
    });
  }

  static final BirdAudio instance = BirdAudio._();

  static const _channel = MethodChannel('kiosk/audio');

  String? _playing;

  /// The asset that is playing now, or null.
  String? get playing => _playing;

  /// Starts the clip, or stops it if it is already playing.
  Future<void> toggle(String asset) async {
    if (_playing == asset) return stop();
    _playing = asset;
    notifyListeners();
    try {
      await _channel.invokeMethod<void>('play', 'flutter_assets/$asset');
    } on PlatformException {
      _failed();
    } on MissingPluginException {
      _failed();
    }
  }

  Future<void> stop() async {
    if (_playing == null) return;
    _playing = null;
    notifyListeners();
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException {
      // Nothing to stop.
    } on MissingPluginException {
      // No native player (tests).
    }
  }

  void _failed() {
    _playing = null;
    notifyListeners();
  }
}
