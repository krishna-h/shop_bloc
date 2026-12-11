part of 'cart_view_model.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartItemAdded extends CartEvent {
  final Product product;
  final int quantity;
  const CartItemAdded(this.product, {this.quantity = 1});
  @override
  List<Object?> get props => [product, quantity];
}

class CartItemRemoved extends CartEvent {
  final Product product;
  const CartItemRemoved(this.product);
  @override
  List<Object?> get props => [product];
}

class CartQuantityChanged extends CartEvent {
  final Product product;
  final int quantity;
  const CartQuantityChanged(this.product, this.quantity);
  @override
  List<Object?> get props => [product, quantity];
}

class CartCleared extends CartEvent {
  const CartCleared();
}
