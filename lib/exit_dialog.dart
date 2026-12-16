// The "Are you sure?" box shown before the app is closed, from the Back
// button on the home page and from the Exit button in the staff settings.

import 'package:material_ui/material_ui.dart';

import 'kiosk_controller.dart';
import 'theme.dart';

/// Asks whether to quit. True means the visitor chose Exit.
Future<bool> askToExit(BuildContext context, KioskController controller) async {
  final leave = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => ExitDialog(controller: controller),
  );
  return leave == true;
}

/// "Are you sure?" shown when someone tries to leave the app.
class ExitDialog extends StatelessWidget {
  const ExitDialog({super.key, required this.controller});

  final KioskController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    Widget button(String label, {required bool filled, required bool value}) =>
        Expanded(
          child: GestureDetector(
            key: Key(value ? 'exit-yes' : 'exit-no'),
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(value),
            child: Container(
              height: 112,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: filled ? Kiosk.cream : Colors.transparent,
                borderRadius: BorderRadius.circular(60),
                border: Border.all(color: Kiosk.edge(0.35), width: 1.5),
              ),
              child: Text(
                label,
                style: Kiosk.sans(
                  40,
                  weight: FontWeight.w600,
                  color: filled ? Kiosk.ink : Kiosk.cream,
                ),
              ),
            ),
          ),
        );
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 70),
      child: Container(
        padding: const EdgeInsets.fromLTRB(56, 60, 56, 56),
        decoration: BoxDecoration(
          color: Kiosk.sheet,
          borderRadius: BorderRadius.circular(56),
          border: Border.all(color: Kiosk.edge(0.25), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.logout_rounded, size: 76, color: Kiosk.cream),
            const SizedBox(height: 28),
            Text(
              c.t('Exit the app?', 'એપ બંધ કરવી છે?'),
              textAlign: TextAlign.center,
              style: Kiosk.serif(58),
            ),
            const SizedBox(height: 20),
            Text(
              c.t(
                'Are you sure you want to quit the application?',
                'શું તમે ખરેખર એપ્લિકેશન બંધ કરવા માંગો છો?',
              ),
              textAlign: TextAlign.center,
              style: Kiosk.sans(38, color: Kiosk.sage, height: 1.4),
            ),
            const SizedBox(height: 48),
            Row(
              children: [
                button(c.t('Stay', 'રહો'), filled: true, value: false),
                const SizedBox(width: 24),
                button(c.t('Exit', 'બહાર નીકળો'), filled: false, value: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
