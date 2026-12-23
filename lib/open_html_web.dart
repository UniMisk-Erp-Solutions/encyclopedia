import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Opens [html] as a page in a new browser tab.
void openHtmlPage(String html) {
  final blobType = globalContext['Blob']! as JSFunction;
  final options = JSObject()..['type'] = 'text/html;charset=utf-8'.toJS;
  final blob = blobType.callAsConstructor<JSObject>(
    <JSAny>[html.toJS].toJS,
    options,
  );
  final url = (globalContext['URL']! as JSObject).callMethod<JSString>(
    'createObjectURL'.toJS,
    blob,
  );
  (globalContext['window']! as JSObject).callMethod<JSAny?>(
    'open'.toJS,
    url,
    '_blank'.toJS,
  );
}
