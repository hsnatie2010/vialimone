import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Section 1: headline, call to action and a placeholder hero visual.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onExploreMenu});

  final VoidCallback onExploreMenu;

  @override
  Widget build(BuildContext context) {
    final bool stacked = !Breakpoints.isDesktop(context);

    return ColoredBox(
      color: AppColors.lemon.withValues(alpha: 0.18),
      child: ContentWidth(
        vertical: stacked ? 48 : 88,
        child: Flex(
          direction: stacked ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Flexible(
              flex: stacked ? 0 : 5,
              child: _HeroCopy(onExploreMenu: onExploreMenu),
            ),
            SizedBox(width: stacked ? 0 : 48, height: stacked ? 32 : 0),
            Flexible(flex: stacked ? 0 : 4, child: const _HeroVisual()),
          ],
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onExploreMenu});

  final VoidCallback onExploreMenu;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool compact = Breakpoints.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'Lemonade & gelato,\nmade fresh daily',
          style: (compact ? text.headlineMedium : text.displaySmall)?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Placeholder tagline for Vialimone. Real copy, photography and '
          'online ordering will land in a later iteration.',
          style: text.bodyLarge?.copyWith(
            color: AppColors.charcoal.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton(
              onPressed: onExploreMenu,
              child: const Text('Explore the menu'),
            ),
            OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Store locator is coming soon.'),
                  ),
                );
              },
              child: const Text('Find our shop'),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[AppColors.lemon, AppColors.pistachio],
          ),
        ),
        child: const Center(
          child: Icon(Icons.image_outlined, size: 72, color: Colors.white),
        ),
      ),
    );
  }
}
