import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'shake.dart';

/// Row of single-digit boxes backed by ONE hidden [TextField].
///
/// Using a single field (instead of one field per box) is what makes it
/// "smart":
/// * SMS autofill works – `AutofillHints.oneTimeCode` shows the code from
///   Messages above the iOS keyboard / Android autofill suggestions.
/// * Pasting "1234" fills every box at once.
/// * Backspace naturally moves back a box; no focus juggling.
/// * Only digits are accepted and input stops at [length].
class OtpInput extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool enabled;
  final bool autofocus;
  final bool obscure;

  /// Increase this to signal a wrong code: the boxes shake, turn red and clear.
  final int errorCount;

  const OtpInput({
    super.key,
    this.length = 4,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.autofocus = true,
    this.obscure = false,
    this.errorCount = 0,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorCount > oldWidget.errorCount) {
      HapticFeedback.heavyImpact();
      _controller.clear();
      _showError = true;
    }
    if (widget.autofocus &&
        widget.enabled &&
        (!oldWidget.enabled || widget.errorCount > oldWidget.errorCount)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _showError = false);
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = _controller.text;
    final focused = _focusNode.hasFocus;

    return Shake(
      trigger: widget.errorCount,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Visible boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.length; i++)
                _Box(
                  char: i < text.length
                      ? (widget.obscure ? '•' : text[i])
                      : null,
                  active:
                      focused &&
                      (i == text.length ||
                          (i == widget.length - 1 &&
                              text.length == widget.length)),
                  color: _showError ? scheme.error : scheme.primary,
                  error: _showError,
                ),
            ],
          ),
          // Invisible field on top: receives taps, typing, paste and autofill.
          Positioned.fill(
            child: TextSelectionTheme(
              data: const TextSelectionThemeData(
                selectionColor: Colors.transparent,
                selectionHandleColor: Colors.transparent,
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                // readOnly (not enabled:false) while busy, so the field keeps
                // focus and the keyboard stays up between attempts.
                readOnly: !widget.enabled,
                autofocus: widget.autofocus,
                onChanged: _onChanged,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                showCursor: false,
                style: const TextStyle(color: Colors.transparent, fontSize: 1),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final String? char;
  final bool active;
  final bool error;
  final Color color;

  const _Box({
    required this.char,
    required this.active,
    required this.error,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filled = char != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      width: 58,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled
            ? color.withValues(alpha: 0.08)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: error || active || filled ? color : scheme.outlineVariant,
          width: active ? 2.2 : 1.4,
        ),
      ),
      child: filled
          ? Text(
              char!,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: error ? scheme.error : scheme.onSurface,
              ),
            )
          : active
          ? Container(width: 2, height: 26, color: color)
          : null,
    );
  }
}
