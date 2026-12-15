// Sends the kiosk back to a clean home screen after a period with no touches.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// How long the kiosk can sit untouched before it goes back to the home page.
const defaultIdleTimeout = Duration(minutes: 10);

/// Watches for touches anywhere in the app (pages, sheets, the tour) and calls
/// [onIdle] once nothing has happened for [timeout]. [activity] lets other
/// things count as activity too: typing on the keyboard sends no touches to
/// Flutter, so the controller's changes are used for that.
class IdleReset extends StatefulWidget {
  const IdleReset({
    super.key,
    required this.child,
    required this.onIdle,
    this.activity,
    this.timeout = defaultIdleTimeout,
  });

  final Widget child;
  final VoidCallback onIdle;
  final Listenable? activity;
  final Duration timeout;

  @override
  State<IdleReset> createState() => _IdleResetState();
}

class _IdleResetState extends State<IdleReset> with WidgetsBindingObserver {
  Timer? _timer;
  late DateTime _last = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.activity?.addListener(_touch);
    _arm(widget.timeout);
  }

  @override
  void didUpdateWidget(IdleReset old) {
    super.didUpdateWidget(old);
    if (old.activity != widget.activity) {
      old.activity?.removeListener(_touch);
      widget.activity?.addListener(_touch);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.activity?.removeListener(_touch);
    _timer?.cancel();
    super.dispose();
  }

  /// Any touch or other activity. Only the time is noted, so this is cheap
  /// even while a finger is dragging.
  void _touch() => _last = DateTime.now();

  void _arm(Duration after) {
    _timer?.cancel();
    _timer = Timer(after, _check);
  }

  /// Fires after the timeout; goes home if nothing happened since, otherwise
  /// waits for the time that is left.
  void _check() {
    final idle = DateTime.now().difference(_last);
    if (idle >= widget.timeout) {
      widget.onIdle();
      _touch();
      _arm(widget.timeout);
    } else {
      _arm(widget.timeout - idle);
    }
  }

  /// Timers can stop while the app is in the background, so check again when
  /// it comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touch(),
      onPointerMove: (_) => _touch(),
      onPointerUp: (_) => _touch(),
      onPointerSignal: (_) => _touch(),
      child: widget.child,
    );
  }
}
