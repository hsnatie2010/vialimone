import 'package:flutter/widgets.dart';

import '../models/cart.dart';
import '../services/api_client.dart';

/// Provides the cart and the API client to the widget tree.
class AppScope extends StatefulWidget {
  const AppScope({super.key, required this.child, this.apiClient, this.cart});

  final Widget child;
  final ApiClient? apiClient;
  final Cart? cart;

  static _AppScopeData _of(BuildContext context) {
    final _AppScopeData? data = context
        .dependOnInheritedWidgetOfExactType<_AppScopeData>();
    assert(data != null, 'No AppScope found in the widget tree');
    return data!;
  }

  static Cart cartOf(BuildContext context) => _of(context).cart;

  static ApiClient apiOf(BuildContext context) => _of(context).apiClient;

  @override
  State<AppScope> createState() => _AppScopeState();
}

class _AppScopeState extends State<AppScope> {
  late final Cart _cart = widget.cart ?? Cart();
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();

  @override
  void dispose() {
    if (widget.cart == null) _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cart,
      builder: (BuildContext context, Widget? child) {
        return _AppScopeData(
          cart: _cart,
          apiClient: _apiClient,
          itemCount: _cart.itemCount,
          subtotal: _cart.subtotal,
          child: widget.child,
        );
      },
    );
  }
}

class _AppScopeData extends InheritedWidget {
  const _AppScopeData({
    required this.cart,
    required this.apiClient,
    required this.itemCount,
    required this.subtotal,
    required super.child,
  });

  final Cart cart;
  final ApiClient apiClient;
  final int itemCount;
  final double subtotal;

  @override
  bool updateShouldNotify(_AppScopeData oldWidget) =>
      itemCount != oldWidget.itemCount || subtotal != oldWidget.subtotal;
}
