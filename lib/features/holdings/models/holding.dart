import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'holding.g.dart';

@HiveType(typeId: 4)
class Holding extends Equatable {
  @HiveField(0)
  final String symbol;

  @HiveField(1)
  final int quantity;

  @HiveField(2)
  final String averagePrice; // Stored as String

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePrice,
  });

  Holding copyWith({String? symbol, int? quantity, String? averagePrice}) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      averagePrice: averagePrice ?? this.averagePrice,
    );
  }

  @override
  List<Object?> get props => [symbol, quantity, averagePrice];
}
