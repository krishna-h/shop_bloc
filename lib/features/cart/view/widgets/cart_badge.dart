import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';

class CartBadge extends StatelessWidget {
  final Widget icon;
  const CartBadge({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    final count = context.select((CartViewModel b) => b.state.itemCount);
    return Badge(isLabelVisible: count > 0, label: Text('$count'), child: icon);
  }
}
