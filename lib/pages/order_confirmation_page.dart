import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Shown after an order is accepted by the API.
class OrderConfirmationPage extends StatelessWidget {
  const OrderConfirmationPage({super.key, required this.order});

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Order received')),
      body: SingleChildScrollView(
        child: ContentWidth(
          vertical: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.check_circle_outline,
                size: 56,
                color: AppColors.pistachio,
              ),
              const SizedBox(height: 16),
              Text(
                'Grazie! Your order is in.',
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text('Reference ${order.reference}', style: text.titleMedium),
              const SizedBox(height: 24),
              Text(
                order.fulfillment == Fulfillment.delivery
                    ? 'We will call you to confirm the delivery address.'
                    : 'Collect it at ${order.pickupTime} — we will call if '
                          'anything changes.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 24),
              for (final OrderLineSummary line in order.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${line.quantity} × ${line.itemName}'
                          '${line.sizeLabel == null ? '' : ' (${line.sizeLabel})'}',
                        ),
                      ),
                      Text('\$${line.lineTotal.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              const Divider(height: 32),
              Row(
                children: <Widget>[
                  Text('Total due in cash', style: text.titleMedium),
                  const Spacer(),
                  Text(
                    '\$${order.total.toStringAsFixed(2)}',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context)
                        .popUntil((Route<void> r) => r.isFirst),
                child: const Text('Back to the shop'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
