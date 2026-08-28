import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Widget 1: eyebrow + title + optional subtitle used at the top of sections.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          eyebrow.toUpperCase(),
          style: text.labelLarge?.copyWith(
            color: AppColors.lemonDark,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              subtitle!,
              style: text.bodyLarge?.copyWith(
                color: AppColors.charcoal.withValues(alpha: 0.75),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
