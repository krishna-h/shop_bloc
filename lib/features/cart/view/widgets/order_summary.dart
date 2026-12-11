import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';

class OrderSummary extends StatelessWidget {
  final CartState cart;
  const OrderSummary({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String label, double value, {bool bold = false}) {
      final style = bold
          ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
          : theme.textTheme.bodyMedium;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: style),
            Text(
              value == 0 && label == 'Shipping'
                  ? 'FREE'
                  : '\$${value.toStringAsFixed(2)}',
              style: style,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        row('Subtotal', cart.subtotal),
        row('Shipping', cart.shipping),
        row('Tax (8%)', cart.tax),
        const Divider(),
        row('Total', cart.total, bold: true),
      ],
    );
  }
}
