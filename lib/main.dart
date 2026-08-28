import 'package:flutter/material.dart';

import 'models/cart.dart';
import 'pages/home_page.dart';
import 'services/api_client.dart';
import 'state/app_scope.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const VialimoneApp());
}

class VialimoneApp extends StatelessWidget {
  const VialimoneApp({super.key, this.apiClient, this.cart});

  final ApiClient? apiClient;
  final Cart? cart;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      apiClient: apiClient,
      cart: cart,
      child: MaterialApp(
        title: 'Vialimone — Lemonade & Gelato',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const HomePage(),
      ),
    );
  }
}
