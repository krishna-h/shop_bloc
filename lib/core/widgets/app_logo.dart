import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/theme/app_theme.dart';

/// Brand mark: a shopping bag in a gradient rounded square with a small
/// "sale tag" dot, so the app reads as a store at a glance.
class AppLogoMark extends StatelessWidget {
  final double size;

  /// White tile with a coloured bag, for use on the brand-coloured splash.
  final bool onBrand;
  const AppLogoMark({super.key, this.size = 44, this.onBrand = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        color: onBrand ? Colors.white : null,
        gradient: onBrand
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.brand, AppTheme.brandEnd, Color(0xFFFF7EB3)],
              ),
        boxShadow: [
          BoxShadow(
            color: (onBrand ? Colors.black : AppTheme.brand).withValues(
              alpha: onBrand ? 0.2 : 0.35,
            ),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shopping_bag_rounded,
            color: onBrand ? AppTheme.brand : Colors.white,
            size: size * 0.58,
          ),
          Positioned(
            top: size * 0.14,
            right: size * 0.14,
            child: Container(
              width: size * 0.2,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: size * 0.03),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-tone "ShopBloc" wordmark.
class AppWordmark extends StatelessWidget {
  final double fontSize;

  /// White + amber colours, for the brand-coloured splash.
  final bool onBrand;
  const AppWordmark({super.key, this.fontSize = 22, this.onBrand = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      height: 1.1,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Shop',
            style: base.copyWith(
              color: onBrand ? Colors.white : scheme.onSurface,
            ),
          ),
          TextSpan(
            text: 'Bloc',
            style: base.copyWith(
              color: onBrand
                  ? Colors.amber
                  : scheme.brightness == Brightness.dark
                  ? const Color(0xFFB9A8FF)
                  : AppTheme.brand,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mark + wordmark side by side, with an optional line underneath.
class AppLogo extends StatelessWidget {
  final double markSize;
  final String? subtitle;
  const AppLogo({super.key, this.markSize = 42, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogoMark(size: markSize),
        SizedBox(width: markSize * 0.28),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppWordmark(fontSize: markSize * 0.52),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
