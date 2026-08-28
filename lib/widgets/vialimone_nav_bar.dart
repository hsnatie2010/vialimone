import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Top navigation bar. Shows inline destinations on tablet/desktop and a
/// menu button that opens the drawer on mobile.
class VialimoneNavBar extends StatelessWidget implements PreferredSizeWidget {
  const VialimoneNavBar({
    super.key,
    required this.destinations,
    required this.activeIndex,
    required this.onDestinationSelected,
    required this.onMenuPressed,
    required this.onCartPressed,
    required this.cartCount,
  });

  final List<String> destinations;
  final int activeIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onMenuPressed;
  final VoidCallback onCartPressed;
  final int cartCount;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final bool compact = Breakpoints.isMobile(context);

    return Material(
      color: AppColors.cream.withValues(alpha: 0.95),
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: Breakpoints.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 32),
                child: Row(
                  children: <Widget>[
                    const _Wordmark(),
                    const Spacer(),
                    _CartButton(count: cartCount, onPressed: onCartPressed),
                    if (compact)
                      IconButton(
                        onPressed: onMenuPressed,
                        icon: const Icon(Icons.menu),
                        tooltip: 'Open navigation menu',
                      )
                    else ...<Widget>[
                      for (int i = 0; i < destinations.length; i++)
                        _NavLink(
                          label: destinations[i],
                          selected: i == activeIndex,
                          onPressed: () => onDestinationSelected(i),
                        ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () =>
                            onDestinationSelected(destinations.indexOf('Menu')),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Order Now'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'View your order',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          height: 36,
          width: 36,
          decoration: const BoxDecoration(
            color: AppColors.lemon,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.emoji_food_beverage, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          'vialimone',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
      ],
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppColors.lemonDark : AppColors.charcoal,
          textStyle: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
