// Hidden staff settings. Holding the logo in the header for 1.5 seconds
// asks for the staff password, then opens the settings sheet (bird layout:
// 2 or 3 cards per row).

import 'dart:async';
import 'dart:ui' show AppExitType;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'bird_widgets.dart' show sheetHandle, showGlassSheet;
import 'exit_dialog.dart';
import 'kiosk_controller.dart';
import 'theme.dart';

/// Demo password. Change it before the kiosk goes live.
const staffPassword = '578319';

/// Wraps [child] (the Forest Department logo) so that touching it opens the
/// staff login. Nothing shows that the logo is a button, and the settings
/// stay behind the staff password.
/// How long the logo must be pressed before the staff password is asked.
const staffHoldTime = Duration(milliseconds: 1500);

/// Wraps the logo: pressing and holding it for about 1.5 seconds asks for the
/// staff password. A quick tap does nothing, so visitors do not open it by
/// accident.
class StaffHold extends StatefulWidget {
  const StaffHold({super.key, required this.controller, required this.child});

  final KioskController controller;
  final Widget child;

  @override
  State<StaffHold> createState() => _StaffHoldState();
}

class _StaffHoldState extends State<StaffHold> {
  Timer? _timer;

  void _start(PointerDownEvent _) {
    _timer?.cancel();
    _timer = Timer(staffHoldTime, () {
      if (mounted) openStaffSettings(context, widget.controller);
    });
  }

  void _stop([PointerEvent? _]) {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      key: const Key('staff-hold'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: _start,
      onPointerUp: _stop,
      onPointerCancel: _stop,
      child: widget.child,
    );
  }
}

/// Asks for the password, then shows the settings.
Future<void> openStaffSettings(
  BuildContext context,
  KioskController controller,
) async {
  FocusScope.of(context).unfocus();
  final ok = await showGlassSheet<bool>(
    context,
    (_) => _StaffLogin(controller: controller),
  );
  if (ok != true || !context.mounted) return;
  await showGlassSheet<void>(
    context,
    (_) => _StaffSettings(controller: controller),
  );
}

class _StaffLogin extends StatefulWidget {
  const _StaffLogin({required this.controller});

  final KioskController controller;

  @override
  State<_StaffLogin> createState() => _StaffLoginState();
}

class _StaffLoginState extends State<_StaffLogin> {
  final _text = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (_text.text == staffPassword) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _wrong = true);
      _text.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: sheetHandle()),
        const SizedBox(height: 40),
        Row(
          children: [
            Icon(Icons.lock_outline, size: 60, color: Kiosk.cream),
            const SizedBox(width: 24),
            Text(
              c.t('Staff settings', 'સ્ટાફ સેટિંગ્સ'),
              style: Kiosk.serif(66),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          c.t('Enter the staff password.', 'સ્ટાફ પાસવર્ડ દાખલ કરો.'),
          style: Kiosk.sans(36, color: Kiosk.heroSubtitle),
        ),
        const SizedBox(height: 40),
        Glass(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: SizedBox(
            height: 110,
            child: Center(
              child: TextField(
                key: const Key('staff-password'),
                controller: _text,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_wrong) setState(() => _wrong = false);
                },
                cursorColor: Kiosk.cream,
                style: Kiosk.sans(44, weight: FontWeight.w500),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: c.t('Password', 'પાસવર્ડ'),
                  hintStyle: Kiosk.sans(40, color: Kiosk.sage),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _wrong
              ? Padding(
                  padding: const EdgeInsets.only(top: 20, left: 20),
                  child: Text(
                    c.t(
                      'Wrong password. Please try again.',
                      'ખોટો પાસવર્ડ. ફરી પ્રયાસ કરો.',
                    ),
                    style: Kiosk.sans(34, color: _danger),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 44),
        Row(
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: Kiosk.cream,
                minimumSize: const Size(0, 110),
                padding: const EdgeInsets.symmetric(horizontal: 30),
              ),
              child: Text(
                c.t('Cancel', 'રદ કરો'),
                style: Kiosk.sans(36, weight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: FilledButton(
                key: const Key('staff-unlock'),
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: Kiosk.cream,
                  foregroundColor: Kiosk.ink,
                  minimumSize: const Size.fromHeight(110),
                ),
                child: Text(
                  c.t('Unlock', 'ખોલો'),
                  style: Kiosk.sans(
                    38,
                    color: Kiosk.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Color get _danger =>
    Kiosk.light ? const Color(0xFFB3261E) : const Color(0xFFF2A8A0);

/// Closes the app. Android leaves the app's screen; desktop builds end the
/// program.
void exitApplication() {
  if (defaultTargetPlatform == TargetPlatform.android) {
    SystemNavigator.pop();
  } else {
    ServicesBinding.instance.exitApplication(AppExitType.required);
  }
}

class _StaffSettings extends StatelessWidget {
  const _StaffSettings({required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: sheetHandle()),
            const SizedBox(height: 40),
            Text(c.t('Settings', 'સેટિંગ્સ'), style: Kiosk.serif(66)),
            const SizedBox(height: 44),
            Text(c.t('Bird layout', 'પક્ષી ગોઠવણી'), style: Kiosk.serif(48)),
            const SizedBox(height: 10),
            Text(
              c.t(
                'How many bird cards to show in each row.',
                'દરેક હારમાં કેટલાં પક્ષી કાર્ડ બતાવવાં.',
              ),
              style: Kiosk.sans(34, color: Kiosk.heroSubtitle),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: _LayoutOption(
                    key: const Key('layout-2'),
                    columns: 2,
                    label: c.t('2 columns', '2 કૉલમ'),
                    selected: c.columns == 2,
                    onTap: () => c.setColumns(2),
                  ),
                ),
                const SizedBox(width: 30),
                Expanded(
                  child: _LayoutOption(
                    key: const Key('layout-3'),
                    columns: 3,
                    label: c.t('3 columns', '3 કૉલમ'),
                    selected: c.columns == 3,
                    onTap: () => c.setColumns(3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            Text(c.t('Theme', 'થીમ'), style: Kiosk.serif(48)),
            const SizedBox(height: 10),
            Text(
              c.t('The colours of the whole app.', 'આખી એપ્લિકેશનના રંગો.'),
              style: Kiosk.sans(34, color: Kiosk.heroSubtitle),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: _ThemeOption(
                    key: const Key('theme-dark'),
                    icon: Icons.dark_mode_outlined,
                    label: c.t('Dark', 'ઘેરી'),
                    selected: !c.light,
                    onTap: () => c.setLight(false),
                  ),
                ),
                const SizedBox(width: 30),
                Expanded(
                  child: _ThemeOption(
                    key: const Key('theme-light'),
                    icon: Icons.light_mode_outlined,
                    label: c.t('Light', 'આછી'),
                    selected: c.light,
                    onTap: () => c.setLight(true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            FilledButton(
              key: const Key('staff-done'),
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: Kiosk.cream,
                foregroundColor: Kiosk.ink,
                minimumSize: const Size.fromHeight(110),
              ),
              child: Text(
                c.t('Done', 'પૂર્ણ'),
                style: Kiosk.sans(
                  38,
                  color: Kiosk.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            // A web page cannot close itself, so the Exit button is only for
            // the kiosk app.
            if (!kIsWeb) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                key: const Key('exit-app'),
                onPressed: () async {
                  if (await askToExit(context, c)) exitApplication();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: _danger,
                  side: BorderSide(
                    color: _danger.withValues(alpha: 0.6),
                    width: 2,
                  ),
                  minimumSize: const Size.fromHeight(110),
                ),
                icon: const Icon(Icons.exit_to_app, size: 44),
                label: Text(
                  c.t('Exit application', 'એપ્લિકેશન બંધ કરો'),
                  style: Kiosk.sans(
                    38,
                    color: _danger,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 36),
            const PoweredBy(),
          ],
        );
      },
    );
  }
}

/// A choice card for the theme.
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Kiosk.cream : Kiosk.sage;
    return Glass(
      radius: 48,
      tint: selected ? 0.3 : 0.08,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 34),
      child: Column(
        children: [
          Icon(icon, size: 72, color: color),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                size: 44,
                color: color,
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: Kiosk.sans(38, color: color, weight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A choice card with a small picture of the grid.
class _LayoutOption extends StatelessWidget {
  const _LayoutOption({
    super.key,
    required this.columns,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int columns;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Kiosk.cream : Kiosk.sage;
    final gap = columns > 2 ? 12.0 : 16.0;
    return Glass(
      radius: 48,
      tint: selected ? 0.3 : 0.08,
      onTap: onTap,
      padding: const EdgeInsets.all(34),
      child: Column(
        children: [
          // Two rows of little cards.
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) SizedBox(height: gap),
            Row(
              children: [
                for (var i = 0; i < columns; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: columns > 2 ? 0.74 : 0.86,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: selected ? 0.55 : 0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                size: 44,
                color: color,
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: Kiosk.sans(38, color: color, weight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
