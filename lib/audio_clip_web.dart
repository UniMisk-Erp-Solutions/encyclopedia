import 'dart:js_interop';

/// Plays a clip in the browser with a standard audio element.
bool get webAudio => true;

@JS('Audio')
extension type _Audio._(JSObject _) implements JSObject {
  external factory _Audio(String url);
  external JSPromise<JSAny?> play();
  external void pause();
  external set onended(JSFunction? f);
  external set onerror(JSFunction? f);
}

_Audio? _current;

void playClip(String url, void Function() onEnded, void Function() onError) {
  stopClip();
  final audio = _Audio(url);
  _current = audio;
  audio.onended = (() {
    if (_current == audio) _current = null;
    onEnded();
  }).toJS;
  audio.onerror = (() {
    if (_current == audio) _current = null;
    onError();
  }).toJS;
  audio.play().toDart.catchError((Object _) {
    if (_current == audio) _current = null;
    onError();
    return null;
  });
}

void stopClip() {
  _current?.onended = null;
  _current?.onerror = null;
  _current?.pause();
  _current = null;
}
