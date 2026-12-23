import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

const _key = 'byteosaurus-theme';

/// true = light, false = dark. The saved choice, else the computer's setting.
bool? loadStoredLight() {
  try {
    final storage = _window.getProperty<JSObject>('localStorage'.toJS);
    final saved = storage.callMethod<JSAny?>('getItem'.toJS, _key.toJS);
    if (saved.isA<JSString>()) {
      final value = (saved as JSString).toDart;
      if (value == 'light') return true;
      if (value == 'dark') return false;
    }
    final query = _window.callMethod<JSObject>(
      'matchMedia'.toJS,
      '(prefers-color-scheme: light)'.toJS,
    );
    return query.getProperty<JSBoolean>('matches'.toJS).toDart;
  } catch (_) {
    return null;
  }
}

void storeLight(bool light) {
  try {
    final storage = _window.getProperty<JSObject>('localStorage'.toJS);
    storage.callMethod<JSAny?>(
      'setItem'.toJS,
      _key.toJS,
      (light ? 'light' : 'dark').toJS,
    );
  } catch (_) {}
}
