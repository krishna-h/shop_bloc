import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shop_bloc/data/repositories/product_repository.dart';
import 'package:shop_bloc/data/models/product.dart';

part 'product_event.dart';
part 'product_state.dart';

/// ViewModel for the product feature: holds UI state, talks to repositories.
class ProductViewModel extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;

  ProductViewModel(this.repository) : super(const ProductLoading()) {
    on<LoadProducts>((event, emit) async {
      emit(const ProductLoading());
      try {
        final products = await repository.fetchProducts(
          category: event.category,
        );
        emit(ProductLoaded(products, category: event.category));
      } catch (e) {
        emit(ProductError(e.toString()));
      }
    });
  }
}
