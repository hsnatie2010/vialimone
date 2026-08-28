import 'package:flutter/material.dart';

import '../data/placeholder_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/highlight_tile.dart';
import '../widgets/responsive_grid.dart';
import '../widgets/section_header.dart';

/// Section 3: what makes the shop different.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.mist.withValues(alpha: 0.45),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SectionHeader(
              eyebrow: 'Our story',
              title: 'A small shop with a big citrus habit',
              subtitle:
                  'Placeholder story copy for Vialimone. Swap this out with '
                  'the real brand narrative before launch.',
            ),
            const SizedBox(height: 32),
            ResponsiveGrid(
              minItemWidth: 240,
              children: <Widget>[
                for (final Highlight highlight in PlaceholderContent.highlights)
                  HighlightTile(highlight: highlight),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
