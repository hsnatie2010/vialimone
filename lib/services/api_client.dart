import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cart.dart';
import '../models/menu.dart';
import '../models/order.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Talks to the Vialimone FastAPI backend.
///
/// Point a build at a deployed API with:
/// `flutter build web --dart-define=API_BASE_URL=https://api.example.com`
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _http = httpClient ?? http.Client(),
      _baseUrl = baseUrl ?? defaultBaseUrl;

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  final http.Client _http;
  final String _baseUrl;

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<List<MenuItem>> fetchMenu() async {
    final http.Response response = await _http.get(_uri('/api/menu'));
    if (response.statusCode != 200) {
      throw ApiException('Could not load the menu (${response.statusCode}).');
    }
    final List<dynamic> payload =
        jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return <MenuItem>[
      for (final dynamic item in payload)
        MenuItem.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<PlacedOrder> submitOrder({
    required Fulfillment fulfillment,
    required String customerName,
    required String phone,
    required List<CartLine> lines,
    String notes = '',
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? postalCode,
    String? pickupTime,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'fulfillment': fulfillment.wireValue,
      'customer_name': customerName,
      'phone': phone,
      'notes': notes,
      'address_line1': addressLine1,
      'address_line2': addressLine2,
      'city': city,
      'postal_code': postalCode,
      'pickup_time': pickupTime,
      'items': <Map<String, dynamic>>[
        for (final CartLine line in lines)
          <String, dynamic>{
            'menu_item_id': line.item.id,
            'size_id': line.size?.id,
            'quantity': line.quantity,
          },
      ],
    };

    final http.Response response = await _http.post(
      _uri('/api/orders'),
      headers: const <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw ApiException(
        'The order could not be placed (${response.statusCode}). '
        'Please check your details and try again.',
      );
    }

    return PlacedOrder.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }
}
