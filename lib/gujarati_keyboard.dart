// The Gujarati on-screen keyboard. While the language is Gujarati, the search
// box uses this keyboard instead of the phone's own one, so the visitor can
// only type Gujarati, whatever keyboards are installed on the phone.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'kiosk_controller.dart';
import 'theme.dart';

const _keyHeight = 98.0;
const _keyGap = 9.0;
const _sidePad = 18.0;
const _rows = 6;

/// How tall the keyboard is, so the page can leave room under the list.
double gujaratiKeyboardHeight(BuildContext context) =>
    _rows * (_keyHeight + _keyGap) + 22 + MediaQuery.paddingOf(context).bottom;

/// A mark that only exists after a letter is shown on a dotted circle.
const _dot = '\u25CC';

const _consonants = <List<String>>[
  ['ક', 'ખ', 'ગ', 'ઘ', 'ઙ', 'ચ', 'છ', 'જ', 'ઝ', 'ઞ'],
  ['ટ', 'ઠ', 'ડ', 'ઢ', 'ણ', 'ત', 'થ', 'દ', 'ધ', 'ન'],
  ['પ', 'ફ', 'બ', 'ભ', 'મ', 'ય', 'ર', 'લ', 'વ', 'શ'],
  ['ષ', 'સ', 'હ', 'ળ', 'ક્ષ', 'જ્ઞ', '\u0A82', '\u0A83', '\u0A81', '\u0ACD'],
  [
    '\u0ABE',
    '\u0ABF',
    '\u0AC0',
    '\u0AC1',
    '\u0AC2',
    '\u0AC3',
    '\u0AC7',
    '\u0AC8',
    '\u0ACB',
    '\u0ACC',
  ],
];

const _vowels = <List<String>>[
  ['અ', 'આ', 'ઇ', 'ઈ', 'ઉ', 'ઊ', 'ઋ', 'એ', 'ઐ', 'ઓ'],
  ['૧', '૨', '૩', '૪', '૫', '૬', '૭', '૮', '૯', '૦'],
  ['ઔ', 'ઍ', 'ઑ', '\u0AC5', '\u0AC9'],
];

/// Signs that are written on or after a letter are shown on a dotted circle.
bool _isMark(String s) {
  final c = s.codeUnitAt(0);
  return c >= 0x0A81 && c <= 0x0A83 || c >= 0x0ABC && c <= 0x0ACD;
}

class GujaratiKeyboard extends StatefulWidget {
  const GujaratiKeyboard({super.key, required this.controller});

  final KioskController controller;

  @override
  State<GujaratiKeyboard> createState() => _GujaratiKeyboardState();
}

class _GujaratiKeyboardState extends State<GujaratiKeyboard> {
  bool _vowelPage = false;
  Timer? _repeat;

  KioskController get _c => widget.controller;

  void _type(String s) {
    HapticFeedback.selectionClick();
    _c.setQuery(_c.query + s);
  }

  void _backspace() {
    final text = _c.query;
    if (text.isEmpty) return;
    // One letter or sign at a time.
    final runes = text.runes.toList()..removeLast();
    _c.setQuery(String.fromCharCodes(runes));
  }

  void _startBackspace() {
    HapticFeedback.selectionClick();
    _backspace();
    _repeat?.cancel();
    _repeat = Timer(const Duration(milliseconds: 420), () {
      _repeat = Timer.periodic(
        const Duration(milliseconds: 70),
        (_) => _backspace(),
      );
    });
  }

  void _stopBackspace() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  Widget _key(
    Widget child, {
    required VoidCallback onDown,
    VoidCallback? onUp,
    bool accent = false,
    int flex = 1,
    Key? key,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _keyGap / 2),
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => onDown(),
          onTapUp: (_) => onUp?.call(),
          onTapCancel: () => onUp?.call(),
          child: Container(
            height: _keyHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent
                  ? Kiosk.cream.withValues(alpha: 0.9)
                  : Kiosk.cream.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Kiosk.edge(0.2), width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _letter(String s) {
    final mark = _isMark(s);
    return _key(
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(mark ? '$_dot$s' : s, style: Kiosk.sans(48, height: 1.1)),
      ),
      onDown: () => _type(s),
    );
  }

  Widget _row(List<String> keys) => Padding(
    padding: const EdgeInsets.only(bottom: _keyGap),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final k in keys) _letter(k),
        // Short rows keep the keys the same width as full rows.
        for (var i = keys.length; i < 10; i++) Expanded(child: SizedBox()),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final rows = _vowelPage ? _vowels : _consonants;
    final pad = MediaQuery.paddingOf(context).bottom;
    return TextFieldTapRegion(
      child: Container(
        key: const Key('gujarati-keyboard'),
        padding: EdgeInsets.fromLTRB(_sidePad, 14, _sidePad, 8 + pad),
        decoration: BoxDecoration(
          color: Kiosk.sheet,
          border: Border(top: BorderSide(color: Kiosk.edge(0.2))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in rows) _row(r),
            // Keep the keyboard the same height on both pages.
            for (var i = rows.length; i < 5; i++)
              const SizedBox(height: _keyHeight + _keyGap),
            Row(
              children: [
                _key(
                  Text(
                    _vowelPage ? 'ક ખ' : 'અ આ',
                    style: Kiosk.sans(38, weight: FontWeight.w600),
                  ),
                  key: const Key('gk-page'),
                  flex: 2,
                  onDown: () => setState(() => _vowelPage = !_vowelPage),
                ),
                _key(
                  Text(
                    _c.t('space', 'જગ્યા'),
                    style: Kiosk.sans(34, color: Kiosk.sage),
                  ),
                  key: const Key('gk-space'),
                  flex: 4,
                  onDown: () => _type(' '),
                ),
                _key(
                  Icon(Icons.backspace_outlined, size: 46, color: Kiosk.cream),
                  key: const Key('gk-back'),
                  flex: 2,
                  onDown: _startBackspace,
                  onUp: _stopBackspace,
                ),
                _key(
                  Icon(Icons.search, size: 50, color: Kiosk.ink),
                  key: const Key('gk-search'),
                  flex: 2,
                  accent: true,
                  onDown: () => FocusManager.instance.primaryFocus?.unfocus(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
