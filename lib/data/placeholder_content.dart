import 'package:flutter/material.dart';

/// Placeholder models and copy. Replace with real data sources once the
/// backend and menu management are in place.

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
