import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../utils/responsive.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/responsive_grid.dart';
import '../widgets/section_header.dart';

/// Section 2: the menu, loaded from the API.
class MenuSection extends StatefulWidget {
  const MenuSection({super.key, required this.onOpenCart});

  final VoidCallback onOpenCart;

  @override
  State<MenuSection> createState() => _MenuSectionState();
}

class _MenuSectionState extends State<MenuSection> {
  static const List<(String, String)> _categories = <(String, String)>[
    ('all', 'Everything'),
    ('lemonade', 'Lemonade'),
    ('gelato', 'Gelato'),
    ('special', 'Specials'),
  ];

  late Future<List<MenuItem>> _menu;
  String _category = 'all';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _menu = AppScope.apiOf(context).fetchMenu();
  }

  void _reload() {
    setState(() => _menu = AppScope.apiOf(context).fetchMenu());
  }

  void _addToCart(MenuItem item, MenuItemSize? size) {
    AppScope.cartOf(context).add(item, size: size);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.name} added to your order'),
          action: SnackBarAction(
            label: 'View order',
            onPressed: widget.onOpenCart,
          ),
        ),
      );
  }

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
                'Prices, sizes and availability come straight from the shop '
                'database. Pay cash on delivery or at pickup.',
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final (String value, String label) in _categories)
                ChoiceChip(
                  label: Text(label),
                  selected: _category == value,
                  onSelected: (_) => setState(() => _category = value),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FutureBuilder<List<MenuItem>>(
            future: _menu,
            builder:
                (BuildContext context, AsyncSnapshot<List<MenuItem>> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return _MenuError(
                      message: snapshot.error is ApiException
                          ? '${snapshot.error}'
                          : 'The menu service is unreachable right now.',
                      onRetry: _reload,
                    );
                  }

                  final List<MenuItem> items = <MenuItem>[
                    for (final MenuItem item in snapshot.data ?? const [])
                      if (_category == 'all' || item.category == _category)
                        item,
                  ];
                  if (items.isEmpty) {
                    return const Text('Nothing on the menu in this category.');
                  }

                  return ResponsiveGrid(
                    minItemWidth: 260,
                    children: <Widget>[
                      for (final MenuItem item in items)
                        MenuItemCard(
                          item: item,
                          onAdd: (MenuItemSize? size) => _addToCart(item, size),
                        ),
                    ],
                  );
                },
          ),
        ],
      ),
    );
  }
}

class _MenuError extends StatelessWidget {
  const _MenuError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
