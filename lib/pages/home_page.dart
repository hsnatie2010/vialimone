import 'package:flutter/material.dart';

import '../sections/about_section.dart';
import '../sections/hero_section.dart';
import '../sections/menu_section.dart';
import '../sections/visit_section.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/cart_sheet.dart';
import '../widgets/vialimone_nav_bar.dart';

/// Homepage: navbar plus the four scrollable sections.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const List<String> _destinations = <String>[
    'Home',
    'Menu',
    'Our Story',
    'Visit',
  ];

  final List<GlobalKey> _sectionKeys = List<GlobalKey>.generate(
    _destinations.length,
    (_) => GlobalKey(),
  );

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _activeIndex = 0;

  Future<void> _scrollTo(int index) async {
    setState(() => _activeIndex = index);
    final BuildContext? target = _sectionKeys[index].currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool compact = Breakpoints.isMobile(context);

    return Scaffold(
      key: _scaffoldKey,
      appBar: VialimoneNavBar(
        destinations: _destinations,
        activeIndex: _activeIndex,
        onDestinationSelected: _scrollTo,
        onMenuPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        onCartPressed: () => CartSheet.show(context),
        cartCount: AppScope.cartOf(context).itemCount,
      ),
      endDrawer: compact ? _buildDrawer(context) : null,
      bottomNavigationBar: compact
          ? NavigationBar(
              selectedIndex: _activeIndex,
              onDestinationSelected: _scrollTo,
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  label: 'Menu',
                ),
                NavigationDestination(
                  icon: Icon(Icons.info_outline),
                  selectedIcon: Icon(Icons.info),
                  label: 'Story',
                ),
                NavigationDestination(
                  icon: Icon(Icons.place_outlined),
                  selectedIcon: Icon(Icons.place),
                  label: 'Visit',
                ),
              ],
            )
          : null,
      body: SelectionArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: KeyedSubtree(
                key: _sectionKeys[0],
                child: HeroSection(onExploreMenu: () => _scrollTo(1)),
              ),
            ),
            SliverToBoxAdapter(
              child: KeyedSubtree(
                key: _sectionKeys[1],
                child: MenuSection(onOpenCart: () => CartSheet.show(context)),
              ),
            ),
            SliverToBoxAdapter(
              child: KeyedSubtree(
                key: _sectionKeys[2],
                child: const AboutSection(),
              ),
            ),
            SliverToBoxAdapter(
              child: KeyedSubtree(
                key: _sectionKeys[3],
                child: const VisitSection(),
              ),
            ),
            const SliverToBoxAdapter(child: _Footer()),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.cream,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: <Widget>[
            for (int i = 0; i < _destinations.length; i++)
              ListTile(
                title: Text(_destinations[i]),
                selected: i == _activeIndex,
                onTap: () {
                  Navigator.of(context).pop();
                  _scrollTo(i);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.charcoal,
      child: ContentWidth(
        vertical: 32,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '© ${DateTime.now().year} Vialimone — placeholder footer',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
