import 'package:flutter/material.dart';

import '../data/placeholder_content.dart';
import '../utils/responsive.dart';
import '../widgets/product_card.dart';
import '../widgets/responsive_grid.dart';
import '../widgets/section_header.dart';

/// Section 2: featured lemonades and gelato flavours.
class MenuSection extends StatelessWidget {
  const MenuSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ContentWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            eyebrow: 'Menu',
            title: 'Today at the counter',
            subtitle:
                'Placeholder menu items. Pricing and availability will come '
                'from the menu service once it exists.',
          ),
          const SizedBox(height: 32),
          ResponsiveGrid(
            minItemWidth: 260,
            children: <Widget>[
              for (final Product product in PlaceholderContent.products)
                ProductCard(
                  product: product,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} details coming soon.'),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
