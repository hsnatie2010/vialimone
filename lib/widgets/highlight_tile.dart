import 'package:flutter/material.dart';

import '../data/placeholder_content.dart';
import '../theme/app_theme.dart';

/// Widget 3: icon + copy tile used for the shop's selling points.
class HighlightTile extends StatelessWidget {
  const HighlightTile({super.key, required this.highlight});

  final Highlight highlight;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mist),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.lemon.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(highlight.icon, color: AppColors.lemonDark),
          ),
          const SizedBox(height: 16),
          Text(
            highlight.title,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            highlight.description,
            style: text.bodyMedium?.copyWith(
              color: AppColors.charcoal.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
