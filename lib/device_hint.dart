// Tells whether this looks like a weak device (little memory or few CPU
// cores), so low graphics can start from the first frame. Only the browser can
// tell; elsewhere it answers false.
export 'device_hint_stub.dart'
    if (dart.library.js_interop) 'device_hint_web.dart';
