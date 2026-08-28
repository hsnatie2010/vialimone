import 'package:flutter/material.dart';

import '../data/placeholder_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/section_header.dart';

/// Section 4: address, hours and contact details plus a map placeholder.
class VisitSection extends StatelessWidget {
  const VisitSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool stacked = !Breakpoints.isDesktop(context);

    return ContentWidth(
      child: Flex(
        direction: stacked ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Flexible(flex: stacked ? 0 : 1, child: const _VisitDetails()),
          SizedBox(width: stacked ? 0 : 48, height: stacked ? 32 : 0),
          Flexible(flex: stacked ? 0 : 1, child: const _MapPlaceholder()),
        ],
      ),
    );
  }
}

class _VisitDetails extends StatelessWidget {
  const _VisitDetails();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const SectionHeader(
          eyebrow: 'Visit us',
          title: 'Come say ciao',
          subtitle: 'Placeholder contact details for the shop.',
        ),
        const SizedBox(height: 24),
        for (final (String label, String value)
            in PlaceholderContent.visitDetails)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 88,
                  child: Text(
                    label,
                    style: text.labelLarge?.copyWith(
                      color: AppColors.charcoal.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                Expanded(child: Text(value, style: text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.pistachio.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.mist),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.map_outlined, size: 56, color: AppColors.charcoal),
            const SizedBox(height: 12),
            Text(
              'Map placeholder',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
