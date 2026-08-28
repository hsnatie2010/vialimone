import 'package:flutter/material.dart';

import '../models/menu.dart';
import '../theme/app_theme.dart';

/// Menu card with a size selector and an add-to-cart action.
class MenuItemCard extends StatefulWidget {
  const MenuItemCard({super.key, required this.item, required this.onAdd});

  final MenuItem item;
  final void Function(MenuItemSize? size) onAdd;

  @override
  State<MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends State<MenuItemCard> {
  MenuItemSize? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.item.sizes.isEmpty ? null : widget.item.sizes.first;
  }

  double get _price => _selected?.price ?? widget.item.basePrice;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _MenuItemImage(item: widget.item),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        widget.item.name,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '\$${_price.toStringAsFixed(2)}',
                      style: text.titleMedium?.copyWith(
                        color: AppColors.lemonDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.item.description,
                  style: text.bodyMedium?.copyWith(
                    color: AppColors.charcoal.withValues(alpha: 0.7),
                  ),
                ),
                if (widget.item.sizes.length > 1) ...<Widget>[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final MenuItemSize size in widget.item.sizes)
                        ChoiceChip(
                          label: Text(size.label),
                          selected: _selected?.id == size.id,
                          onSelected: (_) => setState(() => _selected = size),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => widget.onAdd(_selected),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Add to order'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemImage extends StatelessWidget {
  const _MenuItemImage({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: item.imageUrl.isEmpty
          ? const _ImageFallback()
          : Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _ImageFallback(),
              loadingBuilder:
                  (
                    BuildContext context,
                    Widget child,
                    ImageChunkEvent? progress,
                  ) {
                    if (progress == null) return child;
                    return const _ImageFallback();
                  },
            ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mist,
      alignment: Alignment.center,
      child: Icon(
        Icons.icecream_outlined,
        size: 48,
        color: AppColors.charcoal.withValues(alpha: 0.4),
      ),
    );
  }
}
