import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/data/models/product.dart';

import 'package:shop_bloc/data/repositories/product_repository.dart';

/// In-memory product catalogue for development.
class MockProductRepository implements ProductRepository {
  static const List<Product> _products = [
    Product(
      id: '1',
      name: 'Wireless Headphones',
      price: 89.99,
      rating: 4.5,
      category: 'Electronics',
      icon: Icons.headphones,
      color: Color(0xFF5C6BC0),
      description: 'Noise-cancelling over-ear headphones with 30-hour battery life and fast charging.',
    ),
    Product(
      id: '2',
      name: 'Smart Watch',
      price: 149.00,
      rating: 4.3,
      category: 'Electronics',
      icon: Icons.watch,
      color: Color(0xFF26A69A),
      description: 'Track fitness, heart rate, sleep and notifications right from your wrist.',
    ),
    Product(
      id: '3',
      name: 'Laptop Pro 14"',
      price: 1199.00,
      rating: 4.8,
      category: 'Electronics',
      icon: Icons.laptop_mac,
      color: Color(0xFF455A64),
      description: 'Lightweight 14-inch laptop with a brilliant display and all-day battery.',
    ),
    Product(
      id: '4',
      name: 'Denim Jacket',
      price: 59.50,
      rating: 4.1,
      category: 'Fashion',
      icon: Icons.checkroom,
      color: Color(0xFF1E88E5),
      description: 'Classic fit denim jacket made from soft, durable cotton.',
    ),
    Product(
      id: '5',
      name: 'Running Sneakers',
      price: 79.99,
      rating: 4.6,
      category: 'Sports',
      icon: Icons.directions_run,
      color: Color(0xFFEF5350),
      description:
          'Breathable, cushioned sneakers built for daily runs and long walks.',
    ),
    Product(
      id: '6',
      name: 'Table Lamp',
      price: 34.90,
      rating: 4.0,
      category: 'Home',
      icon: Icons.light,
      color: Color(0xFFFFA726),
      description: 'Minimalist LED table lamp with three brightness levels.',
    ),
    Product(
      id: '7',
      name: 'Coffee Maker',
      price: 99.00,
      rating: 4.4,
      category: 'Home',
      icon: Icons.coffee_maker,
      color: Color(0xFF8D6E63),
      description:
          'Brew barista-quality coffee at home with a programmable timer.',
    ),
    Product(
      id: '8',
      name: 'Yoga Mat',
      price: 25.00,
      rating: 4.2,
      category: 'Sports',
      icon: Icons.self_improvement,
      color: Color(0xFF66BB6A),
      description: 'Non-slip, eco-friendly yoga mat with extra cushioning.',
    ),
    Product(
      id: '9',
      name: 'Face Serum',
      price: 29.99,
      rating: 4.7,
      category: 'Beauty',
      icon: Icons.spa,
      color: Color(0xFFEC407A),
      description: 'Hydrating vitamin C serum for brighter, smoother skin.',
    ),
    Product(
      id: '10',
      name: 'Sunglasses',
      price: 45.00,
      rating: 4.0,
      category: 'Fashion',
      icon: Icons.wb_sunny,
      color: Color(0xFFFFCA28),
      description: 'Polarized UV400 sunglasses with a lightweight frame.',
    ),
  ];

  @override
  Future<List<Product>> fetchProducts({String? category}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (category == null) return _products;
    return _products.where((p) => p.category == category).toList();
  }

  @override
  Future<List<Product>> search(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q),
        )
        .toList();
  }
}
