import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/theme/app_theme.dart';

/// A frosted text field that matches the glass buttons.
///
/// * Compact (52 pt), placeholder-style label, icon tints on focus.
/// * The rim turns brand-coloured and the field glows softly while focused,
///   and turns red with a red glow when validation fails.
/// * Errors appear under the field with an icon, and clear as soon as the
///   user fixes the value.
///
/// Works inside a [Form] like a [TextFormField] (`validator`, `validate()`).
class GlassField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;

  const GlassField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
  });

  @override
  State<GlassField> createState() => _GlassFieldState();
}

class _GlassFieldState extends State<GlassField> {
  final _focus = FocusNode();
  late bool _hidden = widget.obscure;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? const Color(0xFFB9A8FF) : AppTheme.brand;

    return FormField<String>(
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(widget.controller.text),
      builder: (field) {
        final focused = _focus.hasFocus;
        final error = field.errorText;
        final rimColor = error != null
            ? scheme.error
            : focused
            ? accent
            : (dark
                  ? Colors.white.withValues(alpha: 0.12)
                  : scheme.outlineVariant.withValues(alpha: 0.6));
        final glowColor = error != null ? scheme.error : AppTheme.brand;
        final iconColor = error != null
            ? scheme.error
            : focused
            ? accent
            : scheme.onSurfaceVariant;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: dark
                    ? Colors.white.withValues(alpha: focused ? 0.10 : 0.06)
                    : Colors.white.withValues(alpha: focused ? 0.95 : 0.7),
                border: Border.all(
                  color: rimColor,
                  width: focused || error != null ? 1.5 : 1,
                ),
                boxShadow: focused || error != null
                    ? [
                        BoxShadow(
                          color: glowColor.withValues(
                            alpha: dark ? 0.35 : 0.16,
                          ),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.only(left: 14, right: 4),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      widget.icon,
                      key: ValueKey(iconColor),
                      size: 20,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focus,
                      obscureText: _hidden,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      textCapitalization: widget.textCapitalization,
                      autofillHints: widget.autofillHints,
                      cursorColor: accent,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                      onChanged: (v) {
                        field.didChange(v);
                        // Clear the error as soon as the value is fixed.
                        if (field.hasError) field.validate();
                      },
                      onSubmitted: widget.onSubmitted,
                      decoration: InputDecoration(
                        hintText: widget.hint ?? widget.label,
                        hintStyle: TextStyle(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: false,
                        isCollapsed: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  if (widget.obscure)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: _hidden ? 'Show password' : 'Hide password',
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Icon(
                          _hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          key: ValueKey(_hidden),
                          color: scheme.onSurfaceVariant,
                          size: 20,
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() => _hidden = !_hidden);
                      },
                    )
                  else
                    const SizedBox(width: 10),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 15,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              error,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
