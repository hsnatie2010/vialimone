import 'package:flutter/foundation.dart';

@immutable
class MenuItemSize {
  const MenuItemSize({
    required this.id,
    required this.label,
    required this.price,
  });

  factory MenuItemSize.fromJson(Map<String, dynamic> json) {
    return MenuItemSize(
      id: json['id'] as int,
      label: json['label'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  final int id;
  final String label;
  final double price;
}

@immutable
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.basePrice,
    required this.imageUrl,
    required this.sizes,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as int,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      category: json['category'] as String,
      basePrice: (json['base_price'] as num).toDouble(),
      imageUrl: (json['image_url'] as String?) ?? '',
      sizes: <MenuItemSize>[
        for (final dynamic size
            in (json['sizes'] as List<dynamic>? ?? const []))
          MenuItemSize.fromJson(size as Map<String, dynamic>),
      ],
    );
  }

  final int id;
  final String name;
  final String description;
  final String category;
  final double basePrice;
  final String imageUrl;
  final List<MenuItemSize> sizes;

  double get startingPrice => sizes.isEmpty ? basePrice : sizes.first.price;
}
