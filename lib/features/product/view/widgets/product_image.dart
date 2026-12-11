import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/data/models/product.dart';

/// Placeholder artwork so the app works offline. Swap for Image.network.
class ProductImage extends StatelessWidget {
  final Product product;
  final double iconSize;
  final BorderRadius borderRadius;

  const ProductImage({
    super.key,
    required this.product,
    this.iconSize = 48,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  Widget build(BuildContext context) {
    final c = product.color;
    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(c, Colors.white, 0.35)!,
              c,
              Color.lerp(c, Colors.black, 0.25)!,
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final d = box.biggest.shortestSide;
            return Stack(
              fit: StackFit.expand,
              children: [
                // Soft glossy orbs for depth.
                Positioned(
                  top: -d * 0.35,
                  right: -d * 0.25,
                  child: _orb(d * 0.9, 0.22),
                ),
                Positioned(
                  bottom: -d * 0.4,
                  left: -d * 0.3,
                  child: _orb(d * 0.8, 0.12),
                ),
                Center(
                  child: Icon(
                    product.icon,
                    size: iconSize,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _orb(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          Colors.white.withValues(alpha: alpha),
          Colors.white.withValues(alpha: 0),
        ],
      ),
    ),
  );
}
