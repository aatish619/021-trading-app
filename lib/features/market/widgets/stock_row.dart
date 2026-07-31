import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/stock.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_state.dart';
import 'price_ticker_text.dart';
import '../../orders/widgets/order_ticket_sheet.dart';

class StockRow extends StatelessWidget {
  final String symbol;
  final VoidCallback? onDelete;

  const StockRow({super.key, required this.symbol, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketBloc, MarketState, Stock?>(
      selector: (state) {
        if (state is MarketLoaded) {
          return state.stocks[symbol];
        }
        return null;
      },
      builder: (context, stock) {
        if (stock == null) {
          return const ListTile(title: Text('Loading...'));
        }

        final isUp = stock.isUp;
        final changeColor = isUp ? Colors.green : Colors.red;
        final changeSign = isUp ? '+' : '';

        return RepaintBoundary(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => OrderTicketSheet(symbol: symbol),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Symbol
                    Text(
                      stock.symbol,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Price & Change
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        PriceTickerText(
                          text: stock.ltp.toString(),
                          isUp: isUp,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$changeSign${stock.change} ($changeSign${stock.changePercentage.toStringAsFixed(2)}%)',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: changeColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    if (onDelete != null)
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: Colors.red,
                        ),
                        onPressed: onDelete,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
