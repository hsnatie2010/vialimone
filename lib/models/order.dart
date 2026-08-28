import 'package:flutter/foundation.dart';

enum Fulfillment { delivery, pickup }

extension FulfillmentApi on Fulfillment {
  String get wireValue => name;

  String get label => switch (this) {
    Fulfillment.delivery => 'Delivery',
    Fulfillment.pickup => 'Pickup',
  };
}

@immutable
class OrderLineSummary {
  const OrderLineSummary({
    required this.itemName,
    required this.sizeLabel,
    required this.quantity,
    required this.lineTotal,
  });

  factory OrderLineSummary.fromJson(Map<String, dynamic> json) {
    return OrderLineSummary(
      itemName: json['item_name'] as String,
      sizeLabel: json['size_label'] as String?,
      quantity: json['quantity'] as int,
      lineTotal: (json['line_total'] as num).toDouble(),
    );
  }

  final String itemName;
  final String? sizeLabel;
  final int quantity;
  final double lineTotal;
}

@immutable
class PlacedOrder {
  const PlacedOrder({
    required this.reference,
    required this.fulfillment,
    required this.status,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.pickupTime,
    required this.items,
  });

  factory PlacedOrder.fromJson(Map<String, dynamic> json) {
    return PlacedOrder(
      reference: json['reference'] as String,
      fulfillment: json['fulfillment'] == 'delivery'
          ? Fulfillment.delivery
          : Fulfillment.pickup,
      status: json['status'] as String,
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      pickupTime: json['pickup_time'] as String?,
      items: <OrderLineSummary>[
        for (final dynamic line
            in (json['items'] as List<dynamic>? ?? const []))
          OrderLineSummary.fromJson(line as Map<String, dynamic>),
      ],
    );
  }

  final String reference;
  final Fulfillment fulfillment;
  final String status;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String? pickupTime;
  final List<OrderLineSummary> items;
}
