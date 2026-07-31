import 'package:equatable/equatable.dart';
import 'package:decimal/decimal.dart';

class Stock extends Equatable {
  final String symbol;
  final Decimal ltp;
  final Decimal previousClose;

  const Stock({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
  });

  Decimal get change => ltp - previousClose;

  double get changePercentage {
    if (previousClose == Decimal.zero) return 0.0;
    return (change.toDouble() / previousClose.toDouble()) * 100;
  }

  bool get isUp => change >= Decimal.zero;

  Stock copyWith({String? symbol, Decimal? ltp, Decimal? previousClose}) {
    return Stock(
      symbol: symbol ?? this.symbol,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose ?? this.previousClose,
    );
  }

  @override
  List<Object?> get props => [symbol, ltp, previousClose];
}
