import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/holding.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_state.dart';
import '../../market/bloc/market_bloc.dart';
import '../../market/bloc/market_state.dart';
import '../../orders/widgets/order_ticket_sheet.dart';
import '../../../core/utils/currency_formatter.dart';

enum HoldingSortField { pnl, symbol, currentValue }

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  HoldingSortField _sortField = HoldingSortField.pnl;
  bool _sortAscending = false; // P&L default: descending

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio'),
        actions: [
          PopupMenuButton<HoldingSortField>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort holdings',
            onSelected: (field) {
              setState(() {
                if (_sortField == field) {
                  _sortAscending = !_sortAscending;
                } else {
                  _sortField = field;
                  _sortAscending = field == HoldingSortField.symbol;
                }
              });
            },
            itemBuilder: (context) => [
              _buildSortMenuItem(HoldingSortField.pnl, 'P&L'),
              _buildSortMenuItem(HoldingSortField.symbol, 'Symbol'),
              _buildSortMenuItem(
                HoldingSortField.currentValue,
                'Current Value',
              ),
            ],
          ),
        ],
      ),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state is PortfolioLoading || state is PortfolioInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PortfolioError) {
            return Center(child: Text(state.message));
          }
          if (state is PortfolioLoaded) {
            final balanceInINR = state.walletBalanceInPaise / 100.0;

            return Column(
              children: [
                // Wallet Card
                _WalletCard(balanceInINR: balanceInINR),

                // Aggregate P&L Summary (live updating)
                if (state.holdings.isNotEmpty)
                  _AggregateSummary(holdings: state.holdings),

                SizedBox(height: 10),

                // Sort indicator
                if (state.holdings.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 4.0,
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Holdings',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Sorted by ${_sortField.name.toUpperCase()} ${_sortAscending ? '↑' : '↓'}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Holdings List
                Expanded(
                  child: state.holdings.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 64,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No holdings yet',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Place a buy order to start building your portfolio.',
                                style: TextStyle(color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        )
                      : _SortedHoldingsList(
                          holdings: state.holdings,
                          sortField: _sortField,
                          sortAscending: _sortAscending,
                        ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  PopupMenuItem<HoldingSortField> _buildSortMenuItem(
    HoldingSortField field,
    String label,
  ) {
    final isActive = _sortField == field;
    return PopupMenuItem(
      value: field,
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isActive) ...[
            const Spacer(),
            Icon(
              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16,
            ),
          ],
        ],
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final double balanceInINR;

  const _WalletCard({required this.balanceInINR});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available Margin',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Text(
              CurrencyFormatter.formatINR(balanceInINR),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aggregate summary that reads live prices via BlocSelector.
class _AggregateSummary extends StatelessWidget {
  final List<Holding> holdings;

  const _AggregateSummary({required this.holdings});

  @override
  Widget build(BuildContext context) {
    // We need market state to compute live P&L
    return BlocBuilder<MarketBloc, MarketState>(
      builder: (context, marketState) {
        if (marketState is! MarketLoaded) {
          return const SizedBox.shrink();
        }

        double totalInvested = 0;
        double totalCurrentValue = 0;

        for (final holding in holdings) {
          final avgPrice = double.tryParse(holding.averagePrice) ?? 0.0;
          final ltp = marketState.stocks[holding.symbol]?.ltp.toDouble() ?? 0.0;

          totalInvested += avgPrice * holding.quantity;
          totalCurrentValue += ltp * holding.quantity;
        }

        final totalPnl = totalCurrentValue - totalInvested;
        final totalPnlPercent = totalInvested > 0
            ? (totalPnl / totalInvested) * 100
            : 0.0;
        final isPositive = totalPnl >= 0;
        final pnlColor = isPositive
            ? Colors.green.shade700
            : Colors.red.shade700;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SummaryItem(
                    label: 'Total Invested',
                    value: CurrencyFormatter.formatINR(totalInvested),
                  ),
                  _SummaryItem(
                    label: 'Current Value',
                    value: CurrencyFormatter.formatINR(totalCurrentValue),
                    alignment: CrossAxisAlignment.end,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Total P&L  ',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(
                    isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                    color: pnlColor,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${CurrencyFormatter.formatChange(totalPnl)} (${CurrencyFormatter.formatPercent(totalPnlPercent)})',
                    style: TextStyle(
                      color: pnlColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final CrossAxisAlignment alignment;

  const _SummaryItem({
    required this.label,
    required this.value,
    this.alignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

/// A list that sorts holdings by the selected field using live market data.
class _SortedHoldingsList extends StatelessWidget {
  final List<Holding> holdings;
  final HoldingSortField sortField;
  final bool sortAscending;

  const _SortedHoldingsList({
    required this.holdings,
    required this.sortField,
    required this.sortAscending,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      builder: (context, marketState) {
        if (marketState is! MarketLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        // Create a sorted copy
        final sorted = List<Holding>.from(holdings);
        sorted.sort((a, b) {
          int result;
          switch (sortField) {
            case HoldingSortField.symbol:
              result = a.symbol.compareTo(b.symbol);
            case HoldingSortField.pnl:
              final pnlA = _computePnl(a, marketState);
              final pnlB = _computePnl(b, marketState);
              result = pnlA.compareTo(pnlB);
            case HoldingSortField.currentValue:
              final valA = _computeCurrentValue(a, marketState);
              final valB = _computeCurrentValue(b, marketState);
              result = valA.compareTo(valB);
          }
          return sortAscending ? result : -result;
        });

        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 24, top: 8),
          itemCount: sorted.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            return _HoldingRow(holding: sorted[index]);
          },
        );
      },
    );
  }

  double _computePnl(Holding h, MarketLoaded state) {
    final avg = double.tryParse(h.averagePrice) ?? 0.0;
    final ltp = state.stocks[h.symbol]?.ltp.toDouble() ?? 0.0;
    return (ltp - avg) * h.quantity;
  }

  double _computeCurrentValue(Holding h, MarketLoaded state) {
    final ltp = state.stocks[h.symbol]?.ltp.toDouble() ?? 0.0;
    return ltp * h.quantity;
  }
}

class _HoldingRow extends StatelessWidget {
  final Holding holding;

  const _HoldingRow({required this.holding});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketBloc, MarketState, String>(
      selector: (state) {
        if (state is MarketLoaded) {
          return state.stocks[holding.symbol]?.ltp.toString() ?? '0.00';
        }
        return '0.00';
      },
      builder: (context, currentPriceStr) {
        final currentPrice = double.tryParse(currentPriceStr) ?? 0.0;
        final avgPrice = double.tryParse(holding.averagePrice) ?? 0.0;

        final investedValue = avgPrice * holding.quantity;
        final currentValue = currentPrice * holding.quantity;
        final pnl = currentValue - investedValue;
        final pnlPercentage = investedValue > 0
            ? (pnl / investedValue) * 100
            : 0.0;

        final isPositive = pnl >= 0;
        final pnlColor = isPositive
            ? Colors.green.shade700
            : Colors.red.shade700;

        return RepaintBoundary(
          child: InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => OrderTicketSheet(symbol: holding.symbol),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        holding.symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatINR(currentValue),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Qty: ${holding.quantity} • Avg: ${CurrencyFormatter.formatINR(avgPrice)}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'LTP: ${CurrencyFormatter.formatINR(currentPrice)}',
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Profit & Loss',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${CurrencyFormatter.formatChange(pnl)} (${CurrencyFormatter.formatPercent(pnlPercentage)})',
                        style: TextStyle(
                          color: pnlColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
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
