import 'dart:js_interop';

@JS('navigator.deviceMemory')
external JSNumber? get _deviceMemory;

@JS('navigator.hardwareConcurrency')
external JSNumber? get _cores;

/// True for 4 GB of memory or less, or 2 CPU cores or fewer. Chrome reports
/// memory in rounded steps (0.25 to 8) and leaves it out in other browsers.
bool looksLowEnd() {
  final memory = _deviceMemory?.toDartDouble;
  final cores = _cores?.toDartDouble;
  return (memory != null && memory <= 4) || (cores != null && cores <= 2);
}
