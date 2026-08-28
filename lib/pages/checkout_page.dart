import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../models/order.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'order_confirmation_page.dart';

const double kDeliveryFee = 3.00;

/// Checkout: delivery or pickup details, cash on delivery only.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address1 = TextEditingController();
  final TextEditingController _address2 = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _postalCode = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  Fulfillment _fulfillment = Fulfillment.delivery;
  TimeOfDay? _pickupTime;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address1.dispose();
    _address2.dispose();
    _city.dispose();
    _postalCode.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _required(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $field';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final String phone = (value ?? '').trim();
    if (phone.length < 6) return 'Please enter a reachable phone number';
    if (!RegExp(r'^[0-9+()\-\s]+$').hasMatch(phone)) {
      return 'Digits, spaces and + ( ) - only';
    }
    return null;
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _pickupTime ?? const TimeOfDay(hour: 17, minute: 0),
      helpText: 'Select a pickup time',
    );
    if (picked != null) setState(() => _pickupTime = picked);
  }

  String get _pickupTimeLabel {
    final TimeOfDay? time = _pickupTime;
    if (time == null) return 'Select a pickup time';
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _submit() async {
    final bool detailsValid = _formKey.currentState?.validate() ?? false;
    final bool timeValid =
        _fulfillment == Fulfillment.delivery || _pickupTime != null;

    if (!detailsValid || !timeValid) {
      setState(() {
        _error = timeValid ? null : 'Please pick a time for your pickup order.';
      });
      return;
    }

    final Cart cart = AppScope.cartOf(context);
    final ApiClient api = AppScope.apiOf(context);

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final PlacedOrder order = await api.submitOrder(
        fulfillment: _fulfillment,
        customerName: _name.text,
        phone: _phone.text,
        notes: _notes.text,
        lines: cart.lines,
        addressLine1: _fulfillment == Fulfillment.delivery
            ? _address1.text
            : null,
        addressLine2: _fulfillment == Fulfillment.delivery
            ? _address2.text
            : null,
        city: _fulfillment == Fulfillment.delivery ? _city.text : null,
        postalCode: _fulfillment == Fulfillment.delivery
            ? _postalCode.text
            : null,
        pickupTime: _fulfillment == Fulfillment.pickup
            ? _pickupTimeLabel
            : null,
      );

      if (!mounted) return;
      cart.clear();
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderConfirmationPage(order: order),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Cart cart = AppScope.cartOf(context);
    final double deliveryFee = _fulfillment == Fulfillment.delivery
        ? kDeliveryFee
        : 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        child: ContentWidth(
          vertical: 24,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SegmentedButton<Fulfillment>(
                  segments: const <ButtonSegment<Fulfillment>>[
                    ButtonSegment<Fulfillment>(
                      value: Fulfillment.delivery,
                      label: Text('Delivery'),
                      icon: Icon(Icons.delivery_dining_outlined),
                    ),
                    ButtonSegment<Fulfillment>(
                      value: Fulfillment.pickup,
                      label: Text('Pickup'),
                      icon: Icon(Icons.storefront_outlined),
                    ),
                  ],
                  selected: <Fulfillment>{_fulfillment},
                  onSelectionChanged: (Set<Fulfillment> selection) {
                    setState(() => _fulfillment = selection.first);
                  },
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (String? value) => _required(value, 'name'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validatePhone,
                ),
                const SizedBox(height: 16),
                if (_fulfillment == Fulfillment.delivery) ...<Widget>[
                  TextFormField(
                    controller: _address1,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Street address',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) => _required(value, 'address'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _address2,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Apartment, floor, landmark (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          controller: _city,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'City',
                            border: OutlineInputBorder(),
                          ),
                          validator: (String? value) =>
                              _required(value, 'city'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _postalCode,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Postal code (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(_pickupTimeLabel),
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes for the shop (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                _OrderSummary(cart: cart, deliveryFee: deliveryFee),
                const SizedBox(height: 16),
                const _CodNotice(),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submitting || cart.isEmpty ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Place order'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.cart, required this.deliveryFee});

  final Cart cart;
  final double deliveryFee;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mist),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Order summary',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          for (final CartLine line in cart.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${line.quantity} × ${line.item.name}'
                      '${line.size == null ? '' : ' (${line.size!.label})'}',
                    ),
                  ),
                  Text('\$${line.lineTotal.toStringAsFixed(2)}'),
                ],
              ),
            ),
          const Divider(height: 24),
          _SummaryRow(label: 'Subtotal', value: cart.subtotal),
          _SummaryRow(label: 'Delivery fee', value: deliveryFee),
          const SizedBox(height: 8),
          _SummaryRow(
            label: 'Total',
            value: cart.subtotal + deliveryFee,
            emphasized: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final double value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = emphasized
        ? Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: <Widget>[
          Text(label, style: style),
          const Spacer(),
          Text('\$${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}

class _CodNotice extends StatelessWidget {
  const _CodNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lemon.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: <Widget>[
          Icon(Icons.payments_outlined),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Cash on delivery. Please have the exact amount ready when your '
              'order arrives or when you collect it.',
            ),
          ),
        ],
      ),
    );
  }
}
