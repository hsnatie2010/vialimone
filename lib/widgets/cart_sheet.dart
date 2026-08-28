import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../pages/checkout_page.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';

/// Bottom sheet listing the current order with quantity controls.
class CartSheet extends StatelessWidget {
  const CartSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CartSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Cart cart = AppScope.cartOf(context);
    final TextTheme text = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Your order',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              if (cart.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('Your order is empty. Add something sweet.'),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: cart.lines.length,
                    separatorBuilder: (_, _) => const Divider(height: 24),
                    itemBuilder: (BuildContext context, int index) {
                      final CartLine line = cart.lines[index];
                      return _CartLineTile(line: line, cart: cart);
                    },
                  ),
                ),
              const Divider(height: 32),
              Row(
                children: <Widget>[
                  Text('Subtotal', style: text.titleMedium),
                  const Spacer(),
                  Text(
                    '\$${cart.subtotal.toStringAsFixed(2)}',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Payment is cash on delivery or on pickup.',
                style: text.bodySmall?.copyWith(
                  color: AppColors.charcoal.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: cart.isEmpty
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CheckoutPage(),
                            ),
                          );
                        },
                  child: const Text('Checkout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line, required this.cart});

  final CartLine line;
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                line.item.name,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (line.size != null)
                Text(
                  line.size!.label,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.charcoal.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remove one',
          onPressed: () => cart.setQuantity(line, line.quantity - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('${line.quantity}', style: text.titleSmall),
        IconButton(
          tooltip: 'Add one',
          onPressed: () => cart.setQuantity(line, line.quantity + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
        SizedBox(
          width: 64,
          child: Text(
            '\$${line.lineTotal.toStringAsFixed(2)}',
            textAlign: TextAlign.right,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
