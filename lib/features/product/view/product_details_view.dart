import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';

import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/data/models/product.dart';
import 'package:shop_bloc/features/cart/view/widgets/cart_badge.dart';
import 'package:shop_bloc/features/product/view/widgets/product_image.dart';

class ProductDetailsView extends StatefulWidget {
  final Product product;
  const ProductDetailsView({super.key, required this.product});

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  int _quantity = 1;
  bool _favourite = false;

  void _goToCart() {
    context.read<NavigationViewModel>().select(2);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final theme = Theme.of(context);
    return AuroraBackground(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.all(6),
            child: GlassIconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          actions: [
            GlassIconButton(
              tooltip: 'Favourite',
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (c, a) =>
                    ScaleTransition(scale: a, child: c),
                child: Icon(
                  _favourite ? Icons.favorite_rounded : Icons.favorite_border,
                  key: ValueKey(_favourite),
                  color: _favourite ? Colors.redAccent : null,
                ),
              ),
              onPressed: () => setState(() => _favourite = !_favourite),
            ),
            const SizedBox(width: 10),
            GlassIconButton(
              tooltip: 'Cart',
              icon: const CartBadge(icon: Icon(Icons.shopping_bag_outlined)),
              onPressed: _goToCart,
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            AspectRatio(
              aspectRatio: 1.05,
              child: ProductImage(
                product: p,
                iconSize: 140,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Glass(
                    borderRadius: BorderRadius.circular(20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: Text(
                      p.category.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    p.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        Icon(
                          i <= p.rating.floor()
                              ? Icons.star
                              : (i - p.rating < 1
                                    ? Icons.star_half
                                    : Icons.star_border),
                          size: 20,
                          color: Colors.amber,
                        ),
                      const SizedBox(width: 6),
                      Text('${p.rating} (128 reviews)'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '\$${p.price.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Description', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(p.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('Quantity', style: theme.textTheme.titleMedium),
                      const Spacer(),
                      GlassIconButton(
                        size: 40,
                        icon: const Icon(Icons.remove_rounded),
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '$_quantity',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      GlassIconButton(
                        size: 40,
                        prominent: true,
                        icon: const Icon(Icons.add_rounded),
                        onPressed: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.local_shipping_outlined),
                    title: Text('Free delivery on orders over \$100'),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.assignment_return_outlined),
                    title: Text('7-day easy returns'),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: GlassButton(
                    prominent: false,
                    icon: Icons.add_shopping_cart,
                    child: const Text('Add to cart'),
                    onPressed: () {
                      context.read<CartViewModel>().add(
                        CartItemAdded(p, quantity: _quantity),
                      );
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('Added $_quantity × ${p.name}'),
                            action: SnackBarAction(
                              label: 'VIEW CART',
                              onPressed: _goToCart,
                            ),
                          ),
                        );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassButton(
                    icon: Icons.bolt_rounded,
                    child: const Text('Buy now'),
                    onPressed: () {
                      context.read<CartViewModel>().add(
                        CartItemAdded(p, quantity: _quantity),
                      );
                      _goToCart();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
