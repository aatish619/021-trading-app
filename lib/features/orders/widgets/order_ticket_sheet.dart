import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:decimal/decimal.dart';
import 'package:go_router/go_router.dart';
import '../../holdings/bloc/portfolio_bloc.dart';
import '../../holdings/bloc/portfolio_event.dart';
import '../../holdings/bloc/portfolio_state.dart';
import '../../market/bloc/market_bloc.dart';
import '../../market/bloc/market_state.dart';
import '../../../core/utils/currency_formatter.dart';

class OrderTicketSheet extends StatefulWidget {
  final String symbol;

  const OrderTicketSheet({super.key, required this.symbol});

  @override
  State<OrderTicketSheet> createState() => _OrderTicketSheetState();
}

class _OrderTicketSheetState extends State<OrderTicketSheet> {
  final TextEditingController _qtyController = TextEditingController(text: '1');
  bool _isBuy = true;
  String? _qtyError;
  String? _balanceError;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  /// Validates the quantity input and returns the parsed value, or null if invalid.
  int? _validateQuantity() {
    final text = _qtyController.text.trim();

    if (text.isEmpty) {
      setState(() => _qtyError = 'Quantity is required');
      return null;
    }

    // Check for fractional values
    if (text.contains('.') || text.contains(',')) {
      setState(() => _qtyError = 'Quantity must be a whole number');
      return null;
    }

    final qty = int.tryParse(text);
    if (qty == null) {
      setState(() => _qtyError = 'Enter a valid number');
      return null;
    }

    if (qty <= 0) {
      setState(() => _qtyError = 'Quantity must be greater than zero');
      return null;
    }

    setState(() => _qtyError = null);
    return qty;
  }

  /// Validates balance/holdings constraints. Returns true if valid.
  bool _validateConstraints(int qty, Decimal price) {
    final portfolioState = context.read<PortfolioBloc>().state;
    if (portfolioState is! PortfolioLoaded) return false;

    if (_isBuy) {
      final valueInPaise = (price * Decimal.fromInt(qty) * Decimal.fromInt(100))
          .toBigInt()
          .toInt();
      if (portfolioState.walletBalanceInPaise < valueInPaise) {
        setState(() {
          _balanceError =
              'Insufficient funds. Available: ${CurrencyFormatter.formatPaise(portfolioState.walletBalanceInPaise)}';
        });
        return false;
      }
    } else {
      // SELL
      final holdingIndex = portfolioState.holdings.indexWhere(
        (h) => h.symbol == widget.symbol,
      );
      if (holdingIndex == -1) {
        setState(() => _balanceError = 'You don\'t hold ${widget.symbol}');
        return false;
      }
      if (portfolioState.holdings[holdingIndex].quantity < qty) {
        setState(() {
          _balanceError =
              'Insufficient holdings. You hold ${portfolioState.holdings[holdingIndex].quantity} shares';
        });
        return false;
      }
    }

    setState(() => _balanceError = null);
    return true;
  }

  void _submitOrder(String currentPriceStr) {
    final qty = _validateQuantity();
    if (qty == null) return;

    final price = Decimal.parse(currentPriceStr);
    if (!_validateConstraints(qty, price)) return;

    context.read<PortfolioBloc>().add(
      PlaceOrder(
        symbol: widget.symbol,
        side: _isBuy ? 'BUY' : 'SELL',
        quantity: qty,
        executionPrice: currentPriceStr,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (context, state) {
        if (state is OrderSuccess) {
          // Close the sheet first
          Navigator.pop(context);
          // Navigate to confirmation page
          context.push(
            '/order-confirmation',
            extra: {
              'symbol': widget.symbol,
              'side': _isBuy ? 'BUY' : 'SELL',
              'quantity': int.tryParse(_qtyController.text) ?? 0,
              'executionPrice': state.orderMessage.split('@ ₹').last,
              'orderMessage': state.orderMessage,
            },
          );
        } else if (state is PortfolioError) {
          setState(() => _balanceError = state.message);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header with Live Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.symbol,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                BlocSelector<MarketBloc, MarketState, String>(
                  selector: (state) {
                    if (state is MarketLoaded) {
                      return state.stocks[widget.symbol]?.ltp.toString() ??
                          '0.00';
                    }
                    return '0.00';
                  },
                  builder: (context, price) {
                    return Text(
                      CurrencyFormatter.formatINR(
                        double.tryParse(price) ?? 0.0,
                      ),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Buy / Sell Toggle
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isBuy
                          ? Colors.green
                          : Colors.grey.shade300,
                      foregroundColor: _isBuy ? Colors.white : Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => setState(() {
                      _isBuy = true;
                      _balanceError = null;
                    }),
                    child: const Text(
                      'BUY',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_isBuy
                          ? Colors.red
                          : Colors.grey.shade300,
                      foregroundColor: !_isBuy ? Colors.white : Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => setState(() {
                      _isBuy = false;
                      _balanceError = null;
                    }),
                    child: const Text(
                      'SELL',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Quantity Input with inline validation
            TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                errorText: _qtyError,
                errorMaxLines: 2,
              ),
              onChanged: (_) {
                _validateQuantity();
                _balanceError = null;
                setState(() {});
              },
            ),
            const SizedBox(height: 12),

            // Balance/Holdings error (inline)
            if (_balanceError != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _balanceError!,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),

            // Estimated Value (using Decimal for precision)
            BlocSelector<MarketBloc, MarketState, String>(
              selector: (state) {
                if (state is MarketLoaded) {
                  return state.stocks[widget.symbol]?.ltp.toString() ?? '0.00';
                }
                return '0.00';
              },
              builder: (context, price) {
                final qty = int.tryParse(_qtyController.text) ?? 0;
                final priceDecimal = Decimal.parse(price);
                final totalDecimal = priceDecimal * Decimal.fromInt(qty);

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Est. Order Value',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatINR(totalDecimal.toDouble()),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Submit Button (disabled when validation fails)
            BlocSelector<MarketBloc, MarketState, String>(
              selector: (state) {
                if (state is MarketLoaded) {
                  return state.stocks[widget.symbol]?.ltp.toString() ?? '0.00';
                }
                return '0.00';
              },
              builder: (context, price) {
                final qty = int.tryParse(_qtyController.text.trim());
                final isValid =
                    qty != null &&
                    qty > 0 &&
                    _qtyError == null &&
                    _balanceError == null;

                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isBuy ? Colors.green : Colors.red,
                    disabledBackgroundColor: Colors.grey.shade300,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isValid ? () => _submitOrder(price) : null,
                  child: Text(
                    _isBuy ? 'PLACE BUY ORDER' : 'PLACE SELL ORDER',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
