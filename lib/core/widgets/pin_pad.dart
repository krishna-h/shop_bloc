import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'shake.dart';

/// PIN dots + custom numeric keypad (no system keyboard).
///
/// * Calls [onCompleted] as soon as [length] digits are entered.
/// * Increase [errorCount] to shake the dots and clear the PIN.
/// * Also accepts a hardware keyboard (digits + backspace), handy on
///   simulators, tablets and Chromebooks.
class PinPad extends StatefulWidget {
  final int length;
  final ValueChanged<String> onCompleted;
  final bool enabled;
  final int errorCount;

  const PinPad({
    super.key,
    this.length = 4,
    required this.onCompleted,
    this.enabled = true,
    this.errorCount = 0,
  });

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _showError = false;

  @override
  void didUpdateWidget(PinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorCount > oldWidget.errorCount) {
      HapticFeedback.heavyImpact();
      setState(() {
        _pin = '';
        _showError = true;
      });
    }
  }

  void _press(String digit) {
    if (!widget.enabled || _pin.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += digit;
      _showError = false;
    });
    if (_pin.length == widget.length) widget.onCompleted(_pin);
  }

  void _delete() {
    if (!widget.enabled || _pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final c = event.character;
    if (c != null && RegExp(r'^\d$').hasMatch(c)) {
      _press(c);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _delete();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dotColor = _showError ? scheme.error : scheme.primary;

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Shake(
            trigger: widget.errorCount,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length ? dotColor : Colors.transparent,
                      border: Border.all(
                        color: _showError ? scheme.error : scheme.outline,
                        width: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['', '0', '<'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final key in row)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: switch (key) {
                      '' => const SizedBox(width: 72, height: 72),
                      '<' => _KeyButton(
                        onTap: _delete,
                        child: const Icon(Icons.backspace_outlined),
                      ),
                      _ => _KeyButton(
                        onTap: () => _press(key),
                        child: Text(
                          key,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _KeyButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(width: 72, height: 72, child: Center(child: child)),
      ),
    );
  }
}
