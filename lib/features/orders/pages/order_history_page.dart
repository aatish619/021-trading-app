import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../holdings/bloc/portfolio_bloc.dart';
import '../../holdings/bloc/portfolio_state.dart';
import '../models/trade_order.dart';
import '../../../core/utils/currency_formatter.dart';
import 'package:intl/intl.dart';

enum OrderSortOption { time, symbol, value }

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  static final _dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
  OrderSortOption _sortOption = OrderSortOption.time;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        actions: [
          PopupMenuButton<OrderSortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort Orders',
            onSelected: (option) {
              setState(() {
                _sortOption = option;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: OrderSortOption.time,
                child: Text('Sort by Time (Newest)'),
              ),
              const PopupMenuItem(
                value: OrderSortOption.symbol,
                child: Text('Sort by Symbol'),
              ),
              const PopupMenuItem(
                value: OrderSortOption.value,
                child: Text('Sort by Value (Highest)'),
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
          if (state is PortfolioLoaded) {
            if (state.orders.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No orders yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your executed orders will appear here.',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              );
            }

            final orders = List<TradeOrder>.from(state.orders);
            orders.sort((a, b) {
              switch (_sortOption) {
                case OrderSortOption.time:
                  return b.timestamp.compareTo(a.timestamp);
                case OrderSortOption.symbol:
                  return a.symbol.compareTo(b.symbol);
                case OrderSortOption.value:
                  final valA = (double.tryParse(a.executionPrice) ?? 0) * a.quantity;
                  final valB = (double.tryParse(b.executionPrice) ?? 0) * b.quantity;
                  return valB.compareTo(valA);
              }
            });

            return ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderRow(order: order);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final TradeOrder order;

  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == 'BUY';
    final price = double.tryParse(order.executionPrice) ?? 0.0;
    final totalValue = price * order.quantity;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Symbol + details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isBuy ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isBuy ? 'BUY' : 'SELL',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          order.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      CurrencyFormatter.formatINR(totalValue),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Qty: ${order.quantity} @ ${CurrencyFormatter.formatINR(price)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      _OrderHistoryPageState._dateFormat.format(order.timestamp),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
