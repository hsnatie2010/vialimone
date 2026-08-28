import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:vialimone/main.dart';
import 'package:vialimone/models/cart.dart';
import 'package:vialimone/pages/checkout_page.dart';
import 'package:vialimone/pages/order_confirmation_page.dart';
import 'package:vialimone/sections/about_section.dart';
import 'package:vialimone/sections/hero_section.dart';
import 'package:vialimone/sections/menu_section.dart';
import 'package:vialimone/sections/visit_section.dart';
import 'package:vialimone/services/api_client.dart';
import 'package:vialimone/widgets/vialimone_nav_bar.dart';

final Map<String, dynamic> _menuItem = <String, dynamic>{
  'id': 1,
  'name': 'Classic Lemonade',
  'description': 'Hand pressed lemons.',
  'category': 'lemonade',
  'base_price': 4.5,
  'image_url': '',
  'is_available': true,
  'sizes': <Map<String, dynamic>>[
    <String, dynamic>{'id': 10, 'label': 'Small', 'price': 4.5},
    <String, dynamic>{'id': 11, 'label': 'Large', 'price': 6.5},
  ],
};

MockClient _fakeApi({Map<String, dynamic>? orderResponse}) {
  return MockClient((http.Request request) async {
    if (request.url.path == '/api/menu') {
      return http.Response(
        jsonEncode(<Map<String, dynamic>>[_menuItem]),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    }
    if (request.url.path == '/api/orders' && request.method == 'POST') {
      return http.Response(
        jsonEncode(
          orderResponse ??
              <String, dynamic>{
                'reference': 'VL-TEST1234',
                'fulfillment': jsonDecode(request.body)['fulfillment'],
                'status': 'received',
                'subtotal': 4.5,
                'delivery_fee': 0.0,
                'total': 4.5,
                'pickup_time': jsonDecode(request.body)['pickup_time'],
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'item_name': 'Classic Lemonade',
                    'size_label': 'Small',
                    'quantity': 1,
                    'line_total': 4.5,
                  },
                ],
              },
        ),
        201,
        headers: <String, String>{'content-type': 'application/json'},
      );
    }
    return http.Response('not found', 404);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(1440, 1400),
  Cart? cart,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    VialimoneApp(
      cart: cart,
      apiClient: ApiClient(httpClient: _fakeApi(), baseUrl: 'http://api.test'),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls the target into view when needed, taps it and settles.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders the navbar and all four sections', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byType(VialimoneNavBar), findsOneWidget);
    expect(find.byType(HeroSection), findsOneWidget);
    expect(find.byType(MenuSection), findsOneWidget);

    // Later sections are built lazily, so scroll them into view.
    await tester.scrollUntilVisible(find.byType(AboutSection), 600);
    expect(find.byType(AboutSection), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(VisitSection), 600);
    expect(find.byType(VisitSection), findsOneWidget);
  });

  testWidgets('falls back to bottom navigation on narrow layouts', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, size: const Size(420, 900));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('loads the menu from the API and adds items to the cart', (
    WidgetTester tester,
  ) async {
    final Cart cart = Cart();
    await _pumpApp(tester, cart: cart);

    expect(find.text('Classic Lemonade'), findsOneWidget);

    await _tap(tester, find.text('Large'));
    await _tap(tester, find.text('Add to order'));

    expect(cart.itemCount, 1);
    expect(cart.subtotal, 6.5);
  });

  testWidgets('pickup checkout requires a time and then places the order', (
    WidgetTester tester,
  ) async {
    final Cart cart = Cart();
    await _pumpApp(tester, cart: cart);

    await _tap(tester, find.text('Add to order'));
    await _tap(tester, find.byTooltip('View your order'));
    await _tap(tester, find.text('Checkout'));

    expect(find.byType(CheckoutPage), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Hasan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '+15550100000',
    );

    // Pickup without a time is rejected before hitting the API.
    await _tap(tester, find.text('Pickup'));
    await _tap(tester, find.text('Place order'));
    expect(find.textContaining('pick a time'), findsOneWidget);

    await _tap(tester, find.text('Select a pickup time'));
    await _tap(tester, find.text('OK'));
    await _tap(tester, find.text('Place order'));

    expect(find.byType(OrderConfirmationPage), findsOneWidget);
    expect(find.textContaining('VL-TEST1234'), findsOneWidget);
    expect(cart.isEmpty, isTrue);
  });

  testWidgets('delivery checkout validates the address fields', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, cart: Cart());

    await _tap(tester, find.text('Add to order'));
    await _tap(tester, find.byTooltip('View your order'));
    await _tap(tester, find.text('Checkout'));

    await _tap(tester, find.text('Place order'));

    expect(find.text('Please enter your address'), findsOneWidget);
    expect(find.text('Please enter your city'), findsOneWidget);
  });
}
