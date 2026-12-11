import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';

import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/features/cart/view/widgets/order_summary.dart';
import 'package:shop_bloc/features/product/view/widgets/product_image.dart';
import 'package:shop_bloc/features/checkout/view/checkout_view.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<CartViewModel, CartState>(
      builder: (context, cart) {
        return Scaffold(
          appBar: AppBar(
            flexibleSpace: const GlassBarBackground(),
            title: Text('My Cart (${cart.itemCount})'),
            actions: [
              if (cart.items.isNotEmpty)
                TextButton(
                  onPressed: () =>
                      context.read<CartViewModel>().add(const CartCleared()),
                  child: const Text('Clear'),
                ),
            ],
          ),
          body: cart.items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.remove_shopping_cart_outlined,
                        size: 80,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your cart is empty',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 220,
                        child: GlassButton(
                          icon: Icons.storefront_rounded,
                          onPressed: () =>
                              context.read<NavigationViewModel>().select(0),
                          child: const Text('Start shopping'),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final item = cart.items[i];
                    return Dismissible(
                      key: ValueKey(item.product.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(Icons.delete_outline),
                      ),
                      onDismissed: (_) => context.read<CartViewModel>().add(
                        CartItemRemoved(item.product),
                      ),
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 72,
                                height: 72,
                                child: ProductImage(
                                  product: item.product,
                                  iconSize: 32,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${item.total.toStringAsFixed(2)}',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              GlassIconButton(
                                size: 34,
                                prominent: false,
                                icon: const Icon(Icons.remove_rounded),
                                onPressed: () =>
                                    context.read<CartViewModel>().add(
                                      CartQuantityChanged(
                                        item.product,
                                        item.quantity - 1,
                                      ),
                                    ),
                              ),
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '${item.quantity}',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              GlassIconButton(
                                size: 34,
                                prominent: true,
                                icon: const Icon(Icons.add_rounded),
                                onPressed: () =>
                                    context.read<CartViewModel>().add(
                                      CartQuantityChanged(
                                        item.product,
                                        item.quantity + 1,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
          bottomNavigationBar: cart.items.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Glass(
                      borderRadius: BorderRadius.circular(28),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OrderSummary(cart: cart),
                          const SizedBox(height: 12),
                          GlassButton(
                            icon: Icons.lock_rounded,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CheckoutView(),
                              ),
                            ),
                            child: const Text('Proceed to checkout'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
