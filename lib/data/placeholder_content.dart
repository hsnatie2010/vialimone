import 'package:flutter/material.dart';

/// Placeholder models and copy. Replace with real data sources once the
/// backend and menu management are in place.

@immutable
class Product {
  const Product({
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    required this.tint,
  });

  final String name;
  final String description;
  final String price;
  final IconData icon;
  final Color tint;
}

@immutable
class Highlight {
  const Highlight({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

class PlaceholderContent {
  const PlaceholderContent._();

  static const List<Product> products = <Product>[
    Product(
      name: 'Classic Lemonade',
      description: 'Placeholder copy for our hand pressed Sicilian lemonade.',
      price: '\$4.50',
      icon: Icons.local_drink_outlined,
      tint: Color(0xFFFFF3C4),
    ),
    Product(
      name: 'Pistachio Gelato',
      description: 'Placeholder copy for slow churned Bronte pistachio gelato.',
      price: '\$5.00',
      icon: Icons.icecream_outlined,
      tint: Color(0xFFE3F0DC),
    ),
    Product(
      name: 'Strawberry Sorbet',
      description: 'Placeholder copy for a dairy free summer sorbet.',
      price: '\$4.75',
      icon: Icons.spa_outlined,
      tint: Color(0xFFFBE0E4),
    ),
    Product(
      name: 'Limone Affogato',
      description: 'Placeholder copy for gelato drowned in chilled lemonade.',
      price: '\$6.25',
      icon: Icons.coffee_outlined,
      tint: Color(0xFFEDE7F6),
    ),
  ];

  static const List<Highlight> highlights = <Highlight>[
    Highlight(
      title: 'Fresh Daily',
      description: 'Placeholder text about pressing lemons every morning.',
      icon: Icons.wb_sunny_outlined,
    ),
    Highlight(
      title: 'Small Batch',
      description: 'Placeholder text about churning gelato in small batches.',
      icon: Icons.blender_outlined,
    ),
    Highlight(
      title: 'Local Sourcing',
      description: 'Placeholder text about the farms we buy our fruit from.',
      icon: Icons.eco_outlined,
    ),
    Highlight(
      title: 'Order Ahead',
      description: 'Placeholder text about pickup ordering, coming soon.',
      icon: Icons.shopping_bag_outlined,
    ),
  ];

  static const List<(String, String)> visitDetails = <(String, String)>[
    ('Address', '123 Placeholder Street, Your City'),
    ('Hours', 'Mon - Sun, 11:00 - 22:00 (placeholder)'),
    ('Phone', '+1 (555) 010-0000'),
    ('Email', 'hello@vialimone.example'),
  ];
}
