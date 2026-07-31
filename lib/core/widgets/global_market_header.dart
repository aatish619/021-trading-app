import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/market/bloc/market_bloc.dart';
import '../../features/market/bloc/market_state.dart';
import '../models/stock.dart';
import 'package:decimal/decimal.dart';

class GlobalMarketHeader extends StatelessWidget {
  const GlobalMarketHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      buildWhen: (previous, current) {
        // We only rebuild the outer list when a new stock is added or on initial load
        if (previous is MarketInitial && current is MarketLoaded) return true;
        return false;
      },
      builder: (context, state) {
        if (state is! MarketLoaded) {
          return const SizedBox.shrink();
        }
        
        final symbols = state.stocks.keys.toList();

        return Container(
          height: 30,
          color: Theme.of(context).scaffoldBackgroundColor,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: symbols.length,
            separatorBuilder: (context, index) => const SizedBox(width: 24),
            itemBuilder: (context, index) {
              return _MiniTicker(symbol: symbols[index]);
            },
          ),
        );
      },
    );
  }
}

class _MiniTicker extends StatelessWidget {
  final String symbol;

  const _MiniTicker({required this.symbol});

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
        if (stock == null) return const SizedBox.shrink();

        final isPositive = stock.change >= Decimal.zero;
        final color = isPositive ? Colors.green.shade700 : Colors.red.shade700;
        final sign = isPositive ? '+' : '';

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              stock.symbol,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              stock.ltp.toString(),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$sign${stock.changePercentage.toStringAsFixed(2)}%',
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      },
    );
  }
}
