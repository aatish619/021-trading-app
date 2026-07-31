import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'trade_order.g.dart';

@HiveType(typeId: 3)
class TradeOrder extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String symbol;

  @HiveField(2)
  final String side; // 'BUY' or 'SELL'

  @HiveField(3)
  final int quantity;

  @HiveField(4)
  final String executionPrice; // Stored as String to maintain precision

  @HiveField(5)
  final DateTime timestamp;

  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executionPrice,
    timestamp,
  ];
}
