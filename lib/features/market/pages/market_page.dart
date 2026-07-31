import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_event.dart';
import '../bloc/market_state.dart';
import '../../../core/models/stock.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../orders/widgets/order_ticket_sheet.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  String _activeTickRate = 'Standard';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          // Debug: toggle stress mode indicator
          BlocBuilder<MarketBloc, MarketState>(
            builder: (context, state) {
              if (state is MarketLoaded) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Center(
                    child: Text(
                      '${state.stocks.length} stocks',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.speed),
            onPressed: () => _showTickRateOptions(context),
            tooltip: 'Configure Tick Rate',
          ),
        ],
      ),
      body: BlocBuilder<MarketBloc, MarketState>(
        // Only rebuild the list structure on state type transitions
        buildWhen: (previous, current) {
          if (previous is MarketLoading && current is MarketLoaded) return true;
          if (previous is MarketInitial && current is MarketLoaded) return true;
          return false;
        },
        builder: (context, state) {
          if (state is MarketLoading || state is MarketInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MarketLoaded) {
            final symbols = state.stocks.keys.toList();

            return ListView.builder(
              itemCount: symbols.length,
              itemBuilder: (context, index) {
                return _MarketStockRow(symbol: symbols[index]);
              },
            );
          }

          if (state is MarketError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showTickRateOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Market Tick Rate',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.directions_walk),
                title: const Text('Standard'),
                trailing: _activeTickRate == 'Standard' ? const Icon(Icons.check, color: Colors.blue) : null,
                onTap: () {
                  setState(() => _activeTickRate = 'Standard');
                  Navigator.pop(sheetContext);
                  context.read<MarketBloc>().add(
                    const StartMarketFeed(
                      interval: Duration(milliseconds: 500),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.directions_run),
                title: const Text('Fast'),
                trailing: _activeTickRate == 'Fast' ? const Icon(Icons.check, color: Colors.blue) : null,
                onTap: () {
                  setState(() => _activeTickRate = 'Fast');
                  Navigator.pop(sheetContext);
                  context.read<MarketBloc>().add(
                    const StartMarketFeed(
                      interval: Duration(milliseconds: 100),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.electric_bolt, color: Colors.orange),
                title: const Text('Stress Test'),
                trailing: _activeTickRate == 'Stress Test' ? const Icon(Icons.check, color: Colors.blue) : null,
                onTap: () {
                  setState(() => _activeTickRate = 'Stress Test');
                  Navigator.pop(sheetContext);
                  context.read<MarketBloc>().add(
                    const StartMarketFeed(
                      interval: Duration(milliseconds: 20),
                      stressMode: true,
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

/// Individual stock row that only rebuilds when its specific stock ticks.
class _MarketStockRow extends StatelessWidget {
  final String symbol;

  const _MarketStockRow({required this.symbol});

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
          return const SizedBox(height: 72);
        }

        final isUp = stock.isUp;
        final changeColor = isUp ? Colors.green.shade600 : Colors.red.shade600;

        return RepaintBoundary(
          child: InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => OrderTicketSheet(symbol: symbol),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade100, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side: Symbol
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NSE',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  
                  // Right side: Price & Change
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.formatINR(stock.ltp.toDouble()),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                            color: changeColor,
                            size: 16,
                          ),
                          Text(
                            '${stock.change.toStringAsFixed(2)} (${stock.changePercentage.toStringAsFixed(2)}%)',
                            style: TextStyle(
                              color: changeColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
