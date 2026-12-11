import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final double rating;
  final String category;
  final IconData icon;
  final Color color;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.category,
    required this.icon,
    required this.color,
  });

  @override
  List<Object?> get props => [id];
}
