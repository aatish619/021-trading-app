import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/currency_formatter.dart';

class OrderConfirmationPage extends StatelessWidget {
  final String symbol;
  final String side;
  final int quantity;
  final String executionPrice;
  final String orderMessage;

  const OrderConfirmationPage({
    super.key,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.orderMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isBuy = side == 'BUY';
    final price = double.tryParse(executionPrice) ?? 0.0;
    final totalValue = price * quantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: isBuy ? Colors.green.shade50 : Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 50,
                  color: isBuy ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Order Placed Successfully!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),

              // Order details card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _DetailRow(label: 'Stock', value: symbol),
                      const Divider(height: 24),
                      _DetailRow(
                        label: 'Side',
                        value: side,
                        valueColor: isBuy ? Colors.green : Colors.red,
                      ),
                      const Divider(height: 24),
                      _DetailRow(label: 'Quantity', value: quantity.toString()),
                      const Divider(height: 24),
                      _DetailRow(
                        label: 'Execution Price',
                        value: CurrencyFormatter.formatINR(price),
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        label: 'Total Value',
                        value: CurrencyFormatter.formatINR(totalValue),
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => context.go('/'),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            fontSize: isBold ? 16 : 14,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
