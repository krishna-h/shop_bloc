part of 'product_view_model.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductEvent {
  /// null = all categories
  final String? category;
  const LoadProducts({this.category});
  @override
  List<Object?> get props => [category];
}
