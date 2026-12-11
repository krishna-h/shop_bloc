import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/theme/app_theme.dart';

/// iOS-style frosted "liquid glass" building blocks.
///
/// Glass only looks like glass when something colourful sits behind it, so
/// every screen is placed on an [AuroraBackground].

/// A frosted panel: blurs what is behind it, adds a soft white tint, a thin
/// bright rim and a specular highlight along the top edge.
class Glass extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final double blur;

  /// Optional colour mixed into the glass (for tinted / prominent glass).
  final Color? tint;
  final EdgeInsetsGeometry? padding;

  const Glass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blur = 22,
    this.tint,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = this.tint;

    final fill = tint != null
        ? [tint.withValues(alpha: 0.92), tint.withValues(alpha: 0.72)]
        : dark
        ? [
            Colors.white.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.05),
          ]
        : [
            Colors.white.withValues(alpha: 0.72),
            Colors.white.withValues(alpha: 0.38),
          ];

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: CustomPaint(
          foregroundPainter: _RimPainter(
            borderRadius: borderRadius,
            strong: tint != null || !dark,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: fill,
              ),
            ),
            child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ),
        ),
      ),
    );
  }
}

/// Paints the bright glass rim (strong at the top-left, fading towards the
/// bottom-right) and a soft specular sheen across the top.
class _RimPainter extends CustomPainter {
  final BorderRadius borderRadius;
  final bool strong;
  const _RimPainter({required this.borderRadius, required this.strong});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(0.6);

    // Specular sheen on the upper part.
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [
          Colors.white.withValues(alpha: strong ? 0.28 : 0.12),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, sheen);

    // Rim.
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: strong ? 0.9 : 0.45),
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: strong ? 0.45 : 0.2),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, rim);
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.borderRadius != borderRadius || old.strong != strong;
}

/// Shared press behaviour: squish on touch, light haptic on tap.
class _Pressable extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget Function(bool pressed) builder;
  final String? semanticLabel;
  const _Pressable({
    required this.onPressed,
    required this.builder,
    this.semanticLabel,
  });

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;

  void _set(bool v) {
    if (widget.onPressed != null && _pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: enabled ? 1 : 0.55,
            duration: const Duration(milliseconds: 200),
            child: widget.builder(_pressed),
          ),
        ),
      ),
    );
  }
}

/// A full-width glass button.
///
/// [prominent] buttons are tinted with the brand colour (like iOS's
/// `.glassProminent`); the others are clear frosted glass.
class GlassButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final IconData? icon;
  final bool prominent;
  final bool loading;
  final double height;

  const GlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.prominent = true,
    this.loading = false,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = prominent ? Colors.white : scheme.onSurface;
    final radius = BorderRadius.circular(height / 2);

    return _Pressable(
      onPressed: loading ? null : onPressed,
      builder: (pressed) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: (prominent ? AppTheme.brand : Colors.black).withValues(
                alpha: prominent ? (pressed ? 0.25 : 0.38) : 0.08,
              ),
              blurRadius: pressed ? 12 : 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Glass(
          borderRadius: radius,
          tint: prominent
              ? Color.lerp(
                  AppTheme.brand,
                  AppTheme.brandEnd,
                  pressed ? 0.6 : 0.2,
                )
              : null,
          child: SizedBox(
            height: height,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 20),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: fg,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                  child: loading
                      ? SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: fg,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null) ...[
                              Icon(icon),
                              const SizedBox(width: 8),
                            ],
                            Flexible(child: child),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round glass icon button (app-bar actions, steppers, …).
class GlassIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final double size;
  final String? tooltip;
  final bool prominent;

  const GlassIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.size = 44,
    this.tooltip,
    this.prominent = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = _Pressable(
      onPressed: onPressed,
      semanticLabel: tooltip,
      builder: (_) => Glass(
        borderRadius: BorderRadius.circular(size / 2),
        tint: prominent ? AppTheme.brand : null,
        blur: 16,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                color: prominent ? Colors.white : scheme.onSurface,
                size: size * 0.48,
              ),
              child: icon,
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// Colourful, soft background that gives the glass something to refract.
class AuroraBackground extends StatelessWidget {
  final Widget child;
  const AuroraBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget blob(Alignment a, Color c, double size, double alpha) => Align(
      alignment: a,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              c.withValues(alpha: alpha),
              c.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: dark ? const Color(0xFF0D0A1C) : const Color(0xFFF6F4FF),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: OverflowBox(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              child: SizedBox(
                width: 900,
                height: 1400,
                child: Stack(
                  children: [
                    blob(
                      const Alignment(-0.9, -0.75),
                      AppTheme.brandEnd,
                      560,
                      dark ? 0.55 : 0.45,
                    ),
                    blob(
                      const Alignment(1, -0.35),
                      const Color(0xFFFF7EB3),
                      480,
                      dark ? 0.32 : 0.35,
                    ),
                    blob(
                      const Alignment(-0.6, 0.45),
                      const Color(0xFF4FC3F7),
                      520,
                      dark ? 0.28 : 0.30,
                    ),
                    blob(
                      const Alignment(0.9, 0.95),
                      AppTheme.brand,
                      560,
                      dark ? 0.5 : 0.35,
                    ),
                  ],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Frosted background for transparent app bars: `AppBar(flexibleSpace: ...)`.
class GlassBarBackground extends StatelessWidget {
  const GlassBarBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: (dark ? Colors.black : Colors.white).withValues(
              alpha: dark ? 0.15 : 0.35,
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: dark ? 0.08 : 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A floating glass tab bar with a sliding "lens" behind the selected tab.
class GlassNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<GlassNavItem> items;

  const GlassNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.4 : 0.12),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Glass(
            borderRadius: BorderRadius.circular(36),
            padding: const EdgeInsets.all(6),
            child: SizedBox(
              height: 60,
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / items.length;
                  return Stack(
                    children: [
                      // The sliding lens.
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutBack,
                        left: w * selectedIndex,
                        top: 0,
                        bottom: 0,
                        width: w,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.brand.withValues(
                                  alpha: dark ? 0.55 : 0.22,
                                ),
                                AppTheme.brandEnd.withValues(
                                  alpha: dark ? 0.35 : 0.12,
                                ),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(
                                alpha: dark ? 0.25 : 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            Expanded(
                              child: _NavTile(
                                item: items[i],
                                selected: i == selectedIndex,
                                color: i == selectedIndex
                                    ? (dark ? Colors.white : AppTheme.brand)
                                    : scheme.onSurfaceVariant,
                                onTap: () {
                                  if (i != selectedIndex) {
                                    HapticFeedback.selectionClick();
                                  }
                                  onSelected(i);
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassNavItem {
  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  const GlassNavItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}

class _NavTile extends StatelessWidget {
  final GlassNavItem item;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _NavTile({
    required this.item,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.06 : 1,
          duration: const Duration(milliseconds: 250),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color, size: 25),
                child: selected ? (item.selectedIcon ?? item.icon) : item.icon,
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
