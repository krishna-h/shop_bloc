import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shop_bloc/data/models/cart_item.dart';
import 'package:shop_bloc/data/models/product.dart';

part 'cart_event.dart';
part 'cart_state.dart';

/// ViewModel for the cart feature: holds UI state, talks to repositories.
class CartViewModel extends Bloc<CartEvent, CartState> {
  CartViewModel() : super(const CartState()) {
    on<CartItemAdded>((event, emit) {
      final items = [...state.items];
      final index = items.indexWhere((i) => i.product == event.product);
      if (index >= 0) {
        items[index] = items[index].copyWith(
          quantity: items[index].quantity + event.quantity,
        );
      } else {
        items.add(CartItem(product: event.product, quantity: event.quantity));
      }
      emit(CartState(items: items));
    });

    on<CartItemRemoved>((event, emit) {
      emit(
        CartState(
          items: state.items.where((i) => i.product != event.product).toList(),
        ),
      );
    });

    on<CartQuantityChanged>((event, emit) {
      if (event.quantity <= 0) {
        add(CartItemRemoved(event.product));
        return;
      }
      emit(
        CartState(
          items: state.items
              .map(
                (i) => i.product == event.product
                    ? i.copyWith(quantity: event.quantity)
                    : i,
              )
              .toList(),
        ),
      );
    });

    on<CartCleared>((event, emit) => emit(const CartState()));
  }
}
