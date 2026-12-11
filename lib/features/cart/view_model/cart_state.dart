part of 'cart_view_model.dart';

class CartState extends Equatable {
  final List<CartItem> items;
  const CartState({this.items = const []});

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => items.fold(0, (sum, i) => sum + i.total);
  double get shipping => items.isEmpty || subtotal >= 100 ? 0 : 5.99;
  double get tax => subtotal * 0.08;
  double get total => subtotal + shipping + tax;

  @override
  List<Object?> get props => [items];
}
