import 'package:flutter/foundation.dart';

import 'menu.dart';

@immutable
class CartLine {
  const CartLine({
    required this.item,
    required this.size,
    required this.quantity,
  });

  final MenuItem item;
  final MenuItemSize? size;
  final int quantity;

  String get key => '${item.id}:${size?.id ?? 0}';

  double get unitPrice => size?.price ?? item.basePrice;

  double get lineTotal => unitPrice * quantity;

  CartLine copyWith({int? quantity}) =>
      CartLine(item: item, size: size, quantity: quantity ?? this.quantity);
}

/// In-memory cart. Pricing is recomputed server side when the order is sent.
class Cart extends ChangeNotifier {
  final List<CartLine> _lines = <CartLine>[];

  List<CartLine> get lines => List<CartLine>.unmodifiable(_lines);

  bool get isEmpty => _lines.isEmpty;

  int get itemCount =>
      _lines.fold<int>(0, (int sum, CartLine line) => sum + line.quantity);

  double get subtotal => _lines.fold<double>(
    0,
    (double sum, CartLine line) => sum + line.lineTotal,
  );

  void add(MenuItem item, {MenuItemSize? size, int quantity = 1}) {
    final CartLine candidate = CartLine(
      item: item,
      size: size,
      quantity: quantity,
    );
    final int index = _lines.indexWhere(
      (CartLine line) => line.key == candidate.key,
    );
    if (index == -1) {
      _lines.add(candidate);
    } else {
      _lines[index] = _lines[index].copyWith(
        quantity: _lines[index].quantity + quantity,
      );
    }
    notifyListeners();
  }

  void setQuantity(CartLine line, int quantity) {
    final int index = _lines.indexWhere((CartLine l) => l.key == line.key);
    if (index == -1) return;
    if (quantity <= 0) {
      _lines.removeAt(index);
    } else {
      _lines[index] = _lines[index].copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void remove(CartLine line) => setQuantity(line, 0);

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
