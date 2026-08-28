import 'package:flutter/widgets.dart';

/// Layout breakpoints shared by the web and mobile layouts.
enum ScreenSize { mobile, tablet, desktop }

class Breakpoints {
  const Breakpoints._();

  static const double tablet = 720;
  static const double desktop = 1080;

  /// Maximum width of page content so the web build stays readable on
  /// very wide monitors.
  static const double maxContentWidth = 1180;

  static ScreenSize of(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width >= desktop) return ScreenSize.desktop;
    if (width >= tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenSize.mobile;

  static bool isDesktop(BuildContext context) =>
      of(context) == ScreenSize.desktop;
}

/// Centers page content and applies breakpoint aware horizontal padding.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.vertical = 64});

  final Widget child;
  final double vertical;

  @override
  Widget build(BuildContext context) {
    final double horizontal = switch (Breakpoints.of(context)) {
      ScreenSize.mobile => 20,
      ScreenSize.tablet => 40,
      ScreenSize.desktop => 64,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Breakpoints.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontal,
            vertical: vertical,
          ),
          child: child,
        ),
      ),
    );
  }
}
