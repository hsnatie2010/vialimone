import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vialimone/main.dart';
import 'package:vialimone/sections/about_section.dart';
import 'package:vialimone/sections/hero_section.dart';
import 'package:vialimone/sections/menu_section.dart';
import 'package:vialimone/sections/visit_section.dart';
import 'package:vialimone/widgets/vialimone_nav_bar.dart';

Future<void> _pumpAt(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const VialimoneApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders the navbar and all four sections', (
    WidgetTester tester,
  ) async {
    await _pumpAt(tester, const Size(1440, 1200));

    expect(find.byType(VialimoneNavBar), findsOneWidget);
    expect(find.byType(HeroSection), findsOneWidget);
    expect(find.byType(MenuSection), findsOneWidget);

    // Later sections are built lazily, so scroll them into view.
    await tester.scrollUntilVisible(find.byType(AboutSection), 600);
    expect(find.byType(AboutSection), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(VisitSection), 600);
    expect(find.byType(VisitSection), findsOneWidget);
  });

  testWidgets('shows inline nav links on wide layouts', (
    WidgetTester tester,
  ) async {
    await _pumpAt(tester, const Size(1440, 1200));

    expect(find.widgetWithText(TextButton, 'Menu'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('falls back to bottom navigation on narrow layouts', (
    WidgetTester tester,
  ) async {
    await _pumpAt(tester, const Size(420, 900));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });
}
