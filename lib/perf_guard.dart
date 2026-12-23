// Switches the app to low graphics (no blur) when the computer cannot keep up,
// so a slow PC still scrolls smoothly. Add `?graphics=low` to the address to
// force it, or `?graphics=high` to never switch.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

abstract final class PerfGuard {
  /// The choice in the address bar: 'low', 'high' or null (automatic).
  static String? get forced {
    if (!kIsWeb) return null;
    final q = Uri.base.queryParameters;
    if (q['lite'] == '0') return 'high';
    return q['graphics'];
  }

  static final _slow = <bool>[];
  static var _started = false;

  /// Watches frame times. Call once, after the first frame.
  static void start() {
    if (_started || Kiosk.lite || forced == 'high') return;
    _started = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  static void _onTimings(List<FrameTiming> timings) {
    if (Kiosk.lite) return;
    for (final t in timings) {
      // A frame over 26 ms (below about 40 fps) counts as slow.
      _slow.add(t.totalSpan.inMilliseconds > 26);
    }
    if (_slow.length > 90) _slow.removeRange(0, _slow.length - 90);
    // Decide after at least 30 frames, when a third or more were slow.
    if (_slow.length >= 30 &&
        _slow.where((s) => s).length >= _slow.length * 0.33) {
      _goLow();
    }
  }

  static void _goLow() {
    Kiosk.lite = true;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    PaintingBinding.instance.imageCache
      ..maximumSizeBytes = 40 << 20
      ..maximumSize = 60;
    // Rebuild everything so the blur is dropped at once.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
  }
}
