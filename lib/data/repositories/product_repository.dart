import 'package:shop_bloc/data/models/product.dart';

/// Contract the product/search ViewModels depend on.
abstract interface class ProductRepository {
  static const categories = [
    'Electronics',
    'Fashion',
    'Home',
    'Sports',
    'Beauty',
  ];

  Future<List<Product>> fetchProducts({String? category});
  Future<List<Product>> search(String query);
}
